//! The plain error type of the library.

use core::fmt;

/// An input that breaks a rule. The error names the argument and the rule.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum Error {
    /// The argument `input` breaks `rule`.
    Invalid {
        /// Name of the argument.
        input: &'static str,
        /// The rule that the argument breaks.
        rule: &'static str,
    },
}

impl Error {
    pub(crate) const fn invalid(input: &'static str, rule: &'static str) -> Self {
        Self::Invalid { input, rule }
    }
}

impl fmt::Display for Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::Invalid { input, rule } => write!(f, "`{input}` {rule}"),
        }
    }
}

impl core::error::Error for Error {}
