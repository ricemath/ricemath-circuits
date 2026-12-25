      *> Calls with arrays, strings and records, and calls that the library rejects.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. API.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY RMSTATUS.
       COPY RMSTRUCT.
       01  RC          PIC S9(9) COMP-5.
       01  NO-POINTER  USAGE POINTER VALUE NULL.
       01  OUT-VALUE   USAGE COMP-2.
       01  V-IN        USAGE COMP-2.
       01  V-FORWARD   USAGE COMP-2.
       01  CURRENT-A   USAGE COMP-2.
       01  VALUES-TABLE.
           05  VAL OCCURS 3 USAGE COMP-2.
       01  LEN         PIC 9(18) COMP-5 VALUE 3.
       01  MARK        PIC X(3) VALUE "472".
       01  MARK-LEN    PIC 9(18) COMP-5 VALUE 3.
       01  FAILED      PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
      *> Array and size: a series of three values is their sum.
           COMPUTE VAL(1) = 100
           COMPUTE VAL(2) = 220
           COMPUTE VAL(3) = 330
           CALL "rm_circuits_series" USING BY REFERENCE VALUES-TABLE
               BY VALUE LEN BY REFERENCE OUT-VALUE
               BY VALUE NO-POINTER RETURNING RC
           IF RC NOT = RM-CIRCUITS-OK OR OUT-VALUE NOT = 650
               DISPLAY "FAIL series " RC " " OUT-VALUE
               ADD 1 TO FAILED
           END-IF
      *> A string and its length.
           CALL "rm_circuits_resistor_from_mark" USING BY REFERENCE MARK
               BY VALUE MARK-LEN BY REFERENCE OUT-VALUE
               BY VALUE NO-POINTER RETURNING RC
           IF RC NOT = RM-CIRCUITS-OK OR OUT-VALUE NOT = 4700
               DISPLAY "FAIL resistor_from_mark " RC " " OUT-VALUE
               ADD 1 TO FAILED
           END-IF
      *> A record as output.
           COMPUTE VAL(1) = 10000
           COMPUTE VAL(2) = 1000
           COMPUTE VAL(3) = 1000
           CALL "rm_circuits_timer_555_astable" USING
               BY VALUE VAL(1) BY VALUE VAL(2) BY VALUE VAL(3)
               BY REFERENCE RM-ASTABLE555 BY VALUE NO-POINTER
               RETURNING RC
           IF RC NOT = RM-CIRCUITS-OK
              OR RM-ASTABLE555-PERIOD-S NOT > 0
              OR RM-ASTABLE555-DUTY NOT > 0.5
               DISPLAY "FAIL timer_555_astable " RC
               ADD 1 TO FAILED
           END-IF
      *> Rejected input: a status and a detail record, no stop.
           COMPUTE V-IN = 1
           COMPUTE V-FORWARD = 2
           COMPUTE CURRENT-A = 0.02
           MOVE -1 TO RM-DETAIL-KIND
           CALL "rm_circuits_led_resistor" USING
               BY VALUE V-IN BY VALUE V-FORWARD BY VALUE CURRENT-A
               BY REFERENCE OUT-VALUE BY REFERENCE RM-DETAIL
               RETURNING RC
           IF RC NOT = RM-CIRCUITS-INVALID
              OR RM-DETAIL-KIND NOT = RM-CIRCUITS-INVALID
              OR RM-DETAIL-REASON = SPACES
               DISPLAY "FAIL led_resistor error " RC
               ADD 1 TO FAILED
           END-IF
      *> Rejected input without a detail record.
           CALL "rm_circuits_led_resistor" USING
               BY VALUE V-IN BY VALUE V-FORWARD BY VALUE CURRENT-A
               BY REFERENCE OUT-VALUE BY VALUE NO-POINTER
               RETURNING RC
           IF RC NOT = RM-CIRCUITS-INVALID
               DISPLAY "FAIL led_resistor no detail " RC
               ADD 1 TO FAILED
           END-IF
      *> A null output pointer gives a status.
           CALL "rm_circuits_led_resistor" USING
               BY VALUE V-FORWARD BY VALUE V-IN BY VALUE CURRENT-A
               BY VALUE NO-POINTER BY VALUE NO-POINTER
               RETURNING RC
           IF RC NOT = RM-CIRCUITS-NULL
               DISPLAY "FAIL null out " RC
               ADD 1 TO FAILED
           END-IF
      *> A list of the wrong size gives a status.
           MOVE 0 TO LEN
           CALL "rm_circuits_series" USING BY REFERENCE VALUES-TABLE
               BY VALUE LEN BY REFERENCE OUT-VALUE
               BY VALUE NO-POINTER RETURNING RC
           IF RC = RM-CIRCUITS-OK
               DISPLAY "FAIL empty list " RC
               ADD 1 TO FAILED
           END-IF
           DISPLAY "api checks failed: " FAILED
           IF FAILED NOT = 0
               MOVE 1 TO RETURN-CODE
           END-IF
           STOP RUN.
