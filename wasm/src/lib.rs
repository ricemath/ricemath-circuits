//! WebAssembly build of ricemath-circuits.
//!
//! Every `rm_circuits_*` export of the C interface is also an export of the wasm file. The JavaScript
//! module in `wasm/js/` calls them. This crate adds the three functions that give the caller work memory.
#![expect(unsafe_code, reason = "work memory for WebAssembly")]
#![expect(
    clippy::std_instead_of_core,
    reason = "the crate uses the standard library here"
)]

use std::alloc::{Layout, alloc_zeroed, dealloc};
use std::sync::atomic::{AtomicUsize, Ordering};

pub use ricemath_circuits_capi::*;

static LIVE: AtomicUsize = AtomicUsize::new(0);
const ALIGN: usize = 8;

/// Gives `size` bytes of zeroed memory, or 0 when `size` is 0 or too large.
#[unsafe(no_mangle)]
pub extern "C" fn rm_circuits_wasm_alloc(size: usize) -> *mut u8 {
    let Ok(layout) = Layout::from_size_align(size, ALIGN) else {
        return core::ptr::null_mut();
    };
    if size == 0 {
        return core::ptr::null_mut();
    }
    // SAFETY: the layout has a non-zero size.
    let p = unsafe { alloc_zeroed(layout) };
    if !p.is_null() {
        LIVE.fetch_add(size, Ordering::Relaxed);
    }
    p
}

/// Gives back memory from `rm_circuits_wasm_alloc` with the same `size`.
///
/// # Safety
/// `ptr` must come from `rm_circuits_wasm_alloc(size)` and must not be given back twice.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn rm_circuits_wasm_free(ptr: *mut u8, size: usize) {
    if ptr.is_null() || size == 0 {
        return;
    }
    if let Ok(layout) = Layout::from_size_align(size, ALIGN) {
        // SAFETY: the caller promises that `ptr` came from `rm_circuits_wasm_alloc(size)`.
        unsafe { dealloc(ptr, layout) };
        LIVE.fetch_sub(size, Ordering::Relaxed);
    }
}

/// The number of bytes given out and not yet given back.
#[unsafe(no_mangle)]
pub extern "C" fn rm_circuits_wasm_live_bytes() -> usize {
    LIVE.load(Ordering::Relaxed)
}
