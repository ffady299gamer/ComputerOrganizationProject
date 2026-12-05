; =====================================================================
; MASM-P01 : Sensor Calibration and Deviation Analyzer
; COA Fall 2026 - 32-bit x86, MASM, Irvine32
; Allowed instructions only: MOV, MOVSX, ADD, SUB, INC, LOOP, NOP, CALL
; (no CMP / conditional jumps / MUL / DIV / shifts / XOR)
; =====================================================================
INCLUDE Irvine32.inc
; If your instructor's starter project has COAOutput.inc, you may also
; add:  INCLUDE COAOutput.inc   (this file only needs Irvine32)

.data
; ---------------- INPUT (change these to run T01..T08) ----------------
rawReadings       SBYTE  -128, -2, 0, 127     ; 4 signed 8-bit readings
correction        SBYTE  3                    ; signed 8-bit correction
referenceValue    SWORD  10                   ; signed 16-bit reference

; ---------------- OUTPUT (filled by the program) ----------------------
correctedReadings SDWORD 4 DUP(0)             ; 4 signed 32-bit results
deviations        SDWORD 4 DUP(0)             ; 4 signed 32-bit results
totalDeviation    SDWORD 0                    ; 1 signed 32-bit result

; ---------------- TEXT LABELS (NUL-terminated strings) ----------------
msgTitle     BYTE "SENSOR CALIBRATION AND DEVIATION ANALYZER",0
msgCorrected BYTE "Corrected readings: ",0
msgDev       BYTE "Deviations: ",0
msgTotal     BYTE "Total deviation: ",0
spaceStr     BYTE " ",0

.code
main PROC
    ; -------------------------------------------------------------
    ; Stage 1: Initialize registers
    ; -------------------------------------------------------------
    movsx ebx, correction        ; EBX = correction, sign-extended to 32 bits
    movsx edx, referenceValue    ; EDX = reference,  sign-extended to 32 bits
    mov   edi, 0                 ; EDI = running total (accumulator) = 0
    mov   esi, 0                 ; ESI = index of current reading (0..3)
    mov   ecx, 4                 ; ECX = loop counter = 4 readings

    ; -------------------------------------------------------------
    ; Stage 2: Core calculation (fixed-count loop, 4 iterations)
    ; -------------------------------------------------------------
calcLoop:
    movsx eax, rawReadings[esi]          ; EAX = r(i) sign-extended (8 -> 32 bit)
    add   eax, ebx                       ; EAX = c(i) = r(i) + correction
    mov   correctedReadings[esi*4], eax  ; store c(i)  (SDWORD = 4 bytes -> *4)
    sub   eax, edx                       ; EAX = d(i) = c(i) - referenceValue
    mov   deviations[esi*4], eax         ; store d(i)
    add   edi, eax                       ; total = total + d(i)
    inc   esi                            ; next reading
    loop  calcLoop                       ; ECX = ECX - 1 ; jump if ECX != 0

    ; -------------------------------------------------------------
    ; Stage 3: Complete result storage
    ; -------------------------------------------------------------
    mov   totalDeviation, edi            ; store the sum in memory

resultsReady:                            ; <-- put your debugger breakpoint here
    nop

    ; -------------------------------------------------------------
    ; Stage 4: Display computed results
    ; -------------------------------------------------------------
    mov   edx, OFFSET msgTitle
    call  WriteString
    call  Crlf
    call  Crlf

    ; ---- Corrected readings ----
    mov   edx, OFFSET msgCorrected
    call  WriteString
    mov   esi, 0
    mov   ecx, 4
showCorrected:
    mov   eax, correctedReadings[esi*4]
    call  WriteInt                       ; prints EAX as signed decimal
    mov   edx, OFFSET spaceStr
    call  WriteString
    inc   esi
    loop  showCorrected
    call  Crlf

    ; ---- Deviations ----
    mov   edx, OFFSET msgDev
    call  WriteString
    mov   esi, 0
    mov   ecx, 4
showDeviations:
    mov   eax, deviations[esi*4]
    call  WriteInt
    mov   edx, OFFSET spaceStr
    call  WriteString
    inc   esi
    loop  showDeviations
    call  Crlf

    ; ---- Total deviation ----
    mov   edx, OFFSET msgTotal
    call  WriteString
    mov   eax, totalDeviation
    call  WriteInt
    call  Crlf

    exit
main ENDP
END main