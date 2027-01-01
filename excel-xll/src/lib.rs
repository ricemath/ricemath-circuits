//! Excel XLL add-in of `ricemath-circuits`.
//!
//! The add-in registers one worksheet function `RM.CIRCUITS.<NAME>` for each C function that takes and gives
//! numbers or text. The data structures of the Excel add-in interface are written here from the public
//! documentation of the interface. Unsafe code is only at the boundary, and each use has a `// SAFETY:` comment.
//! An error of the library gives `#NUM!`; an argument that is not a number (or not text) gives `#VALUE!`. A panic
//! never goes through the boundary. `RM.CIRCUITS.LAST_ERROR()` gives the kind and the argument name of the last error.

mod table;

use core::cell::RefCell;
use core::panic::AssertUnwindSafe;
use core::ptr;
use ricemath_circuits_capi as capi;
use std::panic::catch_unwind;

pub use table::NUMERIC;

/// Type code: number.
pub const XLTYPE_NUM: u32 = 0x0001;
/// Type code: text.
pub const XLTYPE_STR: u32 = 0x0002;
/// Type code: error.
pub const XLTYPE_ERR: u32 = 0x0010;
/// Type code: missing argument.
pub const XLTYPE_MISSING: u32 = 0x0080;
/// Flag: the add-in frees the value (Excel calls `xlAutoFree12`).
pub const XLBIT_DLL_FREE: u32 = 0x4000;
/// Error code `#VALUE!`.
pub const XLERR_VALUE: i32 = 15;
/// Error code `#NUM!`.
pub const XLERR_NUM: i32 = 36;

/// The value part of an `Xloper12`.
#[repr(C)]
#[derive(Clone, Copy)]
pub union Val {
    /// A number.
    pub num: f64,
    /// Text: a pointer to a length (in units of 16 bits) and then the units.
    pub str_: *mut u16,
    /// An error code.
    pub err: i32,
    /// The whole value.
    pub raw: u64,
}

impl core::fmt::Debug for Val {
    fn fmt(&self, f: &mut core::fmt::Formatter<'_>) -> core::fmt::Result {
        f.debug_struct("Val").finish_non_exhaustive()
    }
}

/// The value type of the Excel add-in interface (16 bytes on 64-bit Windows).
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct Xloper12 {
    /// The value.
    pub val: Val,
    /// The type and the flags.
    pub xltype: u32,
}

impl Xloper12 {
    /// A number.
    #[must_use]
    pub const fn num(x: f64) -> Self {
        Self {
            val: Val { num: x },
            xltype: XLTYPE_NUM,
        }
    }

    /// An error value.
    #[must_use]
    pub const fn err(code: i32) -> Self {
        Self {
            val: Val { err: code },
            xltype: XLTYPE_ERR,
        }
    }

    /// A missing argument.
    #[must_use]
    pub const fn missing() -> Self {
        Self {
            val: Val { raw: 0 },
            xltype: XLTYPE_MISSING,
        }
    }

    /// Text. `buffer` must stay alive as long as the value.
    #[must_use]
    pub fn text(buffer: &mut Vec<u16>, s: &str) -> Self {
        buffer.clear();
        buffer.push(0);
        buffer.extend(s.encode_utf16().take(usize::from(u16::MAX)));
        let len = u16::try_from(buffer.len() - 1).unwrap_or(u16::MAX);
        if let Some(first) = buffer.first_mut() {
            *first = len;
        }
        Self {
            val: Val {
                str_: buffer.as_mut_ptr(),
            },
            xltype: XLTYPE_STR,
        }
    }

    /// The error code of an error value, or `None`.
    #[must_use]
    pub fn as_err(&self) -> Option<i32> {
        // SAFETY: the type says that the value is an error code.
        if self.xltype & 0x0fff == XLTYPE_ERR {
            // SAFETY: the type tag selects the error union field.
            Some(unsafe { self.val.err })
        } else {
            None
        }
    }

    /// The number of a number value, or `None`.
    #[must_use]
    pub fn as_num(&self) -> Option<f64> {
        // SAFETY: the type says that the value is a number.
        if self.xltype & 0x0fff == XLTYPE_NUM {
            // SAFETY: the type tag selects the numeric union field.
            Some(unsafe { self.val.num })
        } else {
            None
        }
    }
}

/// The name and the help text of an argument.
#[derive(Debug)]
pub struct ArgInfo {
    /// The name (the same as in the C function).
    pub name: &'static str,
    /// The help text that Excel shows.
    pub help: &'static str,
}

/// A worksheet function.
#[derive(Debug)]
pub struct Func {
    /// The name of the exported symbol.
    pub symbol: &'static str,
    /// The name in the worksheet.
    pub name: &'static str,
    /// The help text of the function.
    pub help: &'static str,
    /// The arguments.
    pub args: &'static [ArgInfo],
    /// Calls the exported function with the arguments (a missing one is null).
    pub call: unsafe fn(&[*const Xloper12]) -> *mut Xloper12,
}

/// An error that goes back to the worksheet: the Excel error code and the text for `LAST_ERROR`.
#[derive(Debug)]
pub struct Failure {
    /// `XLERR_VALUE` or `XLERR_NUM`.
    pub err: i32,
    /// Kind, argument name and reason.
    pub text: String,
}

thread_local! {
    static LAST_ERROR: RefCell<String> = const { RefCell::new(String::new()) };
}

fn set_last(text: &str) {
    LAST_ERROR.with(|l| {
        let mut l = l.borrow_mut();
        l.clear();
        l.push_str(text);
    });
}

fn bad_value(argument: &str, reason: &str) -> Failure {
    Failure {
        err: XLERR_VALUE,
        text: format!("value: {argument}: {reason}"),
    }
}

/// Reads a number argument.
///
/// # Errors
/// `#VALUE!` when the argument is null, missing, or not a number.
pub(crate) fn number(p: *const Xloper12, name: &'static str) -> Result<f64, Failure> {
    // SAFETY: Excel gives a valid pointer or the caller of the table gives null; null is handled here.
    let Some(x) = (unsafe { p.as_ref() }) else {
        return Err(bad_value(name, "is missing"));
    };
    x.as_num()
        .ok_or_else(|| bad_value(name, "must be a number"))
}

/// Reads a whole number argument.
///
/// # Errors
/// `#VALUE!` when the argument is not a number or not a whole number.
pub(crate) fn whole(p: *const Xloper12, name: &'static str) -> Result<i32, Failure> {
    let x = number(p, name)?;
    if x.fract() == 0.0 && x >= f64::from(i32::MIN) && x <= f64::from(i32::MAX) {
        #[expect(
            clippy::cast_possible_truncation,
            reason = "the C interface requires i32 and Rust provides no checked conversion from an integral f64"
        )]
        return Ok(x as i32);
    }
    Err(bad_value(name, "must be a whole number"))
}

/// Reads a text argument.
///
/// # Errors
/// `#VALUE!` when the argument is not text.
pub(crate) fn string(p: *const Xloper12, name: &'static str) -> Result<String, Failure> {
    // SAFETY: as in `number`.
    let Some(x) = (unsafe { p.as_ref() }) else {
        return Err(bad_value(name, "is missing"));
    };
    if x.xltype & 0x0fff != XLTYPE_STR {
        return Err(bad_value(name, "must be text"));
    }
    // SAFETY: the checked type tag selects the string pointer field.
    let text = unsafe { x.val.str_ };
    let units = if text.is_null() {
        &[]
    } else {
        // SAFETY: a non-null Excel text pointer starts with its length.
        let len = usize::from(unsafe { *text });
        // SAFETY: the text pointer contains len UTF-16 units after its length.
        unsafe { core::slice::from_raw_parts(text.wrapping_add(1), len) }
    };
    String::from_utf16(units).map_err(|_| bad_value(name, "is not valid text"))
}

fn kind_name(kind: i32) -> &'static str {
    match kind {
        1 => "invalid",
        2 => "length",
        3 => "overflow",
        4 => "null",
        _ => "internal",
    }
}

fn c_text(bytes: &[u8]) -> String {
    let end = bytes.iter().position(|b| *b == 0).unwrap_or(bytes.len());
    String::from_utf8_lossy(bytes.get(..end).unwrap_or(bytes)).into_owned()
}

/// Turns the status of a C function into a result.
///
/// # Errors
/// `#NUM!` when the library rejected the input; `#VALUE!` for the other errors and for a result that is not finite.
pub fn finish(status: i32, detail: &capi::RmCircuitsDetail, out: f64) -> Result<f64, Failure> {
    if status == capi::STATUS_OK {
        return if out.is_finite() {
            Ok(out)
        } else {
            Err(Failure {
                err: XLERR_NUM,
                text: "invalid: result: is not finite".to_string(),
            })
        };
    }
    let text = format!(
        "{}: {}: {}",
        kind_name(status),
        c_text(&detail.argument),
        c_text(&detail.reason)
    );
    let err = if status == capi::STATUS_INVALID || status == capi::STATUS_OVERFLOW {
        XLERR_NUM
    } else {
        XLERR_VALUE
    };
    Err(Failure { err, text })
}

fn give(x: Xloper12) -> *mut Xloper12 {
    Box::into_raw(Box::new(Xloper12 {
        xltype: x.xltype | XLBIT_DLL_FREE,
        ..x
    }))
}

/// Runs a function body. A panic or an error becomes an Excel error value; no panic goes out.
pub fn guard(body: impl FnOnce() -> Result<f64, Failure>) -> *mut Xloper12 {
    match catch_unwind(AssertUnwindSafe(body)) {
        Ok(Ok(v)) => {
            set_last("");
            give(Xloper12::num(v))
        }
        Ok(Err(e)) => {
            set_last(&e.text);
            give(Xloper12::err(e.err))
        }
        Err(_) => {
            set_last("internal: function: panic");
            give(Xloper12::err(XLERR_VALUE))
        }
    }
}

fn give_text(s: &str) -> *mut Xloper12 {
    let mut units: Vec<u16> = vec![0];
    units.extend(s.encode_utf16().take(usize::from(u16::MAX)));
    let len = u16::try_from(units.len() - 1).unwrap_or(u16::MAX);
    if let Some(first) = units.first_mut() {
        *first = len;
    }
    let raw = Box::into_raw(units.into_boxed_slice()).cast::<u16>();
    give(Xloper12 {
        val: Val { str_: raw },
        xltype: XLTYPE_STR,
    })
}

fn mark(
    p: *const Xloper12,
    f: unsafe extern "C" fn(*const u8, usize, *mut f64, *mut capi::RmCircuitsDetail) -> i32,
) -> *mut Xloper12 {
    guard(|| {
        let text = string(p, "text")?;
        let mut out = 0.0_f64;
        let mut detail = capi::RmCircuitsDetail {
            kind: 0,
            argument: [0; 32],
            reason: [0; 96],
        };
        // SAFETY: the pointer and the length describe `text`; `out` and `detail` are live locals.
        let status = unsafe { f(text.as_ptr(), text.len(), &raw mut out, &raw mut detail) };
        finish(status, &detail, out)
    })
}

/// Ohm of a resistor mark such as `472` or `4K7`.
///
/// # Safety
/// The argument is null or points to a valid `Xloper12` that Excel owns.
#[unsafe(no_mangle)]
pub unsafe extern "system" fn xll_resistor_from_mark(text: *const Xloper12) -> *mut Xloper12 {
    mark(text, capi::rm_circuits_resistor_from_mark)
}

/// Picofarad of a capacitor mark such as `104` or `4n7`.
///
/// # Safety
/// The argument is null or points to a valid `Xloper12` that Excel owns.
#[unsafe(no_mangle)]
pub unsafe extern "system" fn xll_capacitor_from_mark(text: *const Xloper12) -> *mut Xloper12 {
    mark(text, capi::rm_circuits_capacitor_from_mark)
}

/// The kind, the argument name and the reason of the last error, or empty text.
///
/// # Safety
/// No argument.
#[unsafe(no_mangle)]
pub unsafe extern "system" fn xll_last_error() -> *mut Xloper12 {
    let text = LAST_ERROR.with(|l| l.borrow().clone());
    give_text(&text)
}

unsafe fn call_resistor_mark(a: &[*const Xloper12]) -> *mut Xloper12 {
    // SAFETY: the caller gives valid pointers or null.
    unsafe { xll_resistor_from_mark(a.first().copied().unwrap_or(ptr::null())) }
}

unsafe fn call_capacitor_mark(a: &[*const Xloper12]) -> *mut Xloper12 {
    // SAFETY: the caller gives valid pointers or null.
    unsafe { xll_capacitor_from_mark(a.first().copied().unwrap_or(ptr::null())) }
}

unsafe fn call_last_error(_: &[*const Xloper12]) -> *mut Xloper12 {
    // SAFETY: no argument.
    unsafe { xll_last_error() }
}

/// The functions of text and the function for the last error.
pub static OTHER: &[Func] = &[
    Func {
        symbol: "xll_resistor_from_mark",
        name: "RM.CIRCUITS.RESISTOR_FROM_MARK",
        help: "Resistance in ohm of a mark such as 472, 4702, 4R7, 4K7 or 4M7.",
        args: &[ArgInfo {
            name: "text",
            help: "The mark as text",
        }],
        call: call_resistor_mark,
    },
    Func {
        symbol: "xll_capacitor_from_mark",
        name: "RM.CIRCUITS.CAPACITOR_FROM_MARK",
        help: "Capacitance in picofarad of a mark such as 47, 104, 4n7, 4p7 or 4u7.",
        args: &[ArgInfo {
            name: "text",
            help: "The mark as text",
        }],
        call: call_capacitor_mark,
    },
    Func {
        symbol: "xll_last_error",
        name: "RM.CIRCUITS.LAST_ERROR",
        help: "Kind, argument name and reason of the last error, or empty text.",
        args: &[],
        call: call_last_error,
    },
];

/// All worksheet functions.
#[must_use]
pub fn all() -> Vec<&'static Func> {
    NUMERIC.iter().chain(OTHER.iter()).collect()
}

/// Frees a value that this add-in gave to Excel.
///
/// # Safety
/// `p` is null or a value that this add-in gave out.
#[unsafe(no_mangle)]
pub unsafe extern "system" fn xlAutoFree12(p: *mut Xloper12) {
    if p.is_null() {
        return;
    }
    // SAFETY: the value came from `give`, a `Box`.
    let x = unsafe { Box::from_raw(p) };
    if x.xltype & 0x0fff == XLTYPE_STR {
        // SAFETY: the type tag selects the string pointer field.
        let text = unsafe { x.val.str_ };
        // SAFETY: give_text allocates a length followed by its UTF-16 text.
        let len = usize::from(unsafe { *text }) + 1;
        // SAFETY: the pointer and length reconstruct the boxed allocation made by give_text.
        unsafe { drop(Box::from_raw(ptr::slice_from_raw_parts_mut(text, len))) };
    }
}

/// Called by Excel when the add-in loads: registers the functions.
///
/// # Safety
/// Called by Excel only.
#[unsafe(no_mangle)]
pub unsafe extern "system" fn xlAutoOpen() -> i32 {
    catch_unwind(register::register_all).unwrap_or(0)
}

/// Called by Excel when the add-in unloads.
///
/// # Safety
/// Called by Excel only.
#[unsafe(no_mangle)]
pub unsafe extern "system" fn xlAutoClose() -> i32 {
    1
}

/// Registration with Excel. Excel gives its call function to a loaded add-in through `XLCall32.dll`.
mod register {
    use super::{Func, Xloper12, all};

    /// The type text of a function: the result and each argument are a value of type `Xloper12`.
    #[must_use]
    pub fn type_text(f: &Func) -> String {
        "Q".repeat(f.args.len() + 1)
    }

    /// The names of the arguments, separated by commas.
    #[must_use]
    pub fn argument_text(f: &Func) -> String {
        f.args.iter().map(|a| a.name).collect::<Vec<_>>().join(",")
    }

    #[cfg(not(windows))]
    pub(super) fn register_all() -> i32 {
        let _ = (all, Xloper12::missing);
        0
    }

    #[cfg(windows)]
    pub(super) fn register_all() -> i32 {
        use core::ffi::{c_char, c_void};
        use core::ptr;

        #[link(name = "kernel32")]
        unsafe extern "system" {
            fn LoadLibraryA(name: *const c_char) -> *mut c_void;
            fn GetProcAddress(module: *mut c_void, name: *const c_char) -> *mut c_void;
        }
        type Excel12v =
            unsafe extern "system" fn(i32, *mut Xloper12, i32, *mut *mut Xloper12) -> i32;
        const XL_GET_NAME: i32 = 0x8009;
        const XL_FREE: i32 = 0x4000;
        const XLF_REGISTER: i32 = 149;

        // SAFETY: both names are zero-ended; the library is the one that Excel documents for add-ins.
        let call: Excel12v = unsafe {
            let module = LoadLibraryA(c"XLCall32.dll".as_ptr());
            if module.is_null() {
                return 0;
            }
            let f = GetProcAddress(module, c"Excel12v".as_ptr());
            if f.is_null() {
                return 0;
            }
            core::mem::transmute::<*mut c_void, Excel12v>(f)
        };
        let mut dll = Xloper12::missing();
        // SAFETY: a documented call with no argument; the result is freed below.
        if unsafe { call(XL_GET_NAME, &raw mut dll, 0, ptr::null_mut()) } != 0 {
            return 0;
        }
        for f in all() {
            let mut buffers: Vec<Vec<u16>> = (0..10 + f.args.len()).map(|_| Vec::new()).collect();
            let procedure = f.symbol;
            let ttext = type_text(f);
            let atext = argument_text(f);
            let mut values: Vec<Xloper12> = Vec::new();
            values.push(dll);
            let texts: [&str; 4] = [procedure, &ttext, f.name, &atext];
            let mut index = 0;
            for t in texts {
                values.push(Xloper12::text(&mut buffers[index], t));
                index += 1;
            }
            values.push(Xloper12::num(1.0));
            values.push(Xloper12::text(&mut buffers[index], "RiceMath Circuits"));
            index += 1;
            values.push(Xloper12::missing());
            values.push(Xloper12::missing());
            values.push(Xloper12::text(&mut buffers[index], f.help));
            index += 1;
            for a in f.args {
                values.push(Xloper12::text(&mut buffers[index], a.help));
                index += 1;
            }
            let mut pointers: Vec<*mut Xloper12> = values.iter_mut().map(|v| &raw mut *v).collect();
            let mut result = Xloper12::missing();
            let count = i32::try_from(pointers.len()).unwrap_or(0);
            // SAFETY: `pointers` has `count` valid values that live until the call returns.
            unsafe { call(XLF_REGISTER, &raw mut result, count, pointers.as_mut_ptr()) };
        }
        let mut free = [&raw mut dll];
        // SAFETY: releases the text that Excel gave for the name of the add-in.
        unsafe { call(XL_FREE, ptr::null_mut(), 1, free.as_mut_ptr()) };
        1
    }
}

pub use register::{argument_text, type_text};
