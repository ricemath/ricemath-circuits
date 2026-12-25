package com.ricemath.circuits;

/** The library rejected an input, or the C library could not be loaded. It has the kind, the argument and the reason. */
public final class CircuitsException extends RuntimeException {
    private static final long serialVersionUID = 1L;

    /** The kind of error. */
    public enum Kind {
        /** An input is not valid (for example, out of range or not finite). */
        INVALID,
        /** A length is wrong, or a buffer is too small. */
        LENGTH,
        /** A number does not fit. */
        OVERFLOW,
        /** A required value is missing (null). */
        NULL,
        /** An internal error of the library. */
        INTERNAL,
        /** The C library could not be loaded. */
        LIBRARY
    }

    /** The kind of error. */
    private final Kind kind;
    /** The rejected argument. */
    private final String argument;
    /** The reason. */
    private final String reason;

    /**
     * Creates an error.
     *
     * @param kind the kind of error
     * @param argument the name of the argument that was rejected (empty when none)
     * @param reason the reason, in plain words
     */
    public CircuitsException(Kind kind, String argument, String reason) {
        super(argument.isEmpty() ? kind + ": " + reason : kind + ": " + argument + ": " + reason);
        this.kind = kind;
        this.argument = argument;
        this.reason = reason;
    }

    /**
     * Gives the kind of error.
     *
     * @return the kind
     */
    public Kind kind() {
        return kind;
    }

    /**
     * Gives the name of the argument that was rejected.
     *
     * @return the argument name, or an empty text
     */
    public String argument() {
        return argument;
    }

    /**
     * Gives the reason.
     *
     * @return the reason
     */
    public String reason() {
        return reason;
    }
}
