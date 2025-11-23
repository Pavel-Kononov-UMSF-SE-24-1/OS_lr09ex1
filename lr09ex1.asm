.386
.model flat, stdcall
option casemap :none

; --- Standard Windows Function Prototypes ---
; We define them manually to avoid needing the external MASM32 SDK
ExitProcess PROTO :DWORD
MessageBoxA PROTO :DWORD, :DWORD, :DWORD, :DWORD
wsprintfA   PROTO C :DWORD, :DWORD, :VARARG

; --- Include Standard Visual Studio Libraries ---
includelib kernel32.lib
includelib user32.lib

.data
    ; Input Data (Task 13 logic)
    myArray     dd  10, 55, 3, 90, 25, 100, 12, 8   ; The array of integers
    arraySize   dd  LENGTHOF myArray                ; The size of the array
    valK        dd  20                              ; The threshold value 'k'
    
    ; Output Data
    msgTitle    db  "Task 13 Result", 0
    msgFmt      db  "Elements greater than %d: %d", 0
    buffer      db  128 dup(?)                      ; Buffer for the formatted string

.code

; ==========================================================
; Procedure: CountGreaterThanK
; Description: Counts the number of elements in an array strictly greater than k.
; Parameters:
;   ptrArray - Pointer to the array
;   count    - Number of elements in the array
;   k        - The threshold value
; Returns:
;   EAX      - The count of elements > k
; ==========================================================
CountGreaterThanK PROC USES esi ecx edx, ptrArray:PTR DWORD, count:DWORD, k:DWORD
    
    mov esi, ptrArray       ; Load address of the array into ESI
    mov ecx, count          ; Load loop counter (number of elements)
    xor eax, eax            ; Clear EAX (this will store our result count)
    
    ; Safety check for empty array
    cmp ecx, 0
    je FunctionEnd

ScanLoop:
    mov edx, [esi]          ; Load current array element into EDX
    
    ; --- LOGIC START ---
    cmp edx, k              ; Compare the array element with k
    jle NotGreater          ; If element <= k, jump to NotGreater (skip increment)
    
    inc eax                 ; If element > k, increment the result counter (EAX)
    ; --- LOGIC END ---

NotGreater:
    add esi, 4              ; Move pointer to the next integer (4 bytes forward)
    loop ScanLoop           ; Decrement ECX and repeat if ECX > 0

FunctionEnd:
    ret                     ; Return to caller (result is in EAX)
CountGreaterThanK ENDP

; ==========================================================
; Main Entry Point
; ==========================================================
main PROC
    ; 1. Call the procedure to process the array
    invoke CountGreaterThanK, ADDR myArray, arraySize, valK
    
    ; 2. Format the output string
    ; EAX currently holds the result from the function.
    ; wsprintfA arguments: buffer, format string, valK, result
    invoke wsprintfA, addr buffer, addr msgFmt, valK, eax
    
    ; 3. Display the result in a MessageBox
    invoke MessageBoxA, 0, addr buffer, addr msgTitle, 0
    
    ; 4. Exit the program properly
    invoke ExitProcess, 0
main ENDP

END main