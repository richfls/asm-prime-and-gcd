title HW6.asm

include irvine32.inc 

;// constants
newLine EQU <0ah, 0dh>

.data

primearray BYTE 10001 dup(1)

userOption BYTE 0h
errorMsg BYTE "You have selected an invalid option.",
					newline, "Please try again.", newline, 0h
.code
main PROC
call clearRegs ;//this clears the registers to 0
call Clrscr
starthere:

call FindPrimes

mov ebx, offset userOption ;// gets the address of userOption and puts it in ebx
call displayMenu

cmp userOption, 1d
jb invalid ;// if userOption is less then 1 then the option is invalid
cmp userOption, 4d
jb driver ;// if userOption is less then 4


;// prints error message
invalid:
push EDX
mov edx, offset errorMsg
call writeString
call waitMsg
pop EDX
jmp starthere

driver:

call pickAProc
call starthere


main ENDP


PickAProc PROC

cmp userOption, 1d
je opt1

cmp userOption, 2d
je opt2

call close


opt1:
push eax
push ebx
mov eax, 10000; upper bound
mov ebx, 2; lower bound
call InputN
call displayResults
pop ebx
pop eax
jmp quitit

opt2:

push eax
push ebx
push esi
mov eax, 5000; upper bound
mov ebx, 0; lower bound
; get a in eax
call InputN
mov esi, eax ; hold in esi
mov eax, 5000; reset upper bound
call InputN
mov ebx, esi; restore a to ebx

push eax
call gcd
mov ebx, eax; ebx stores the gcd
pop eax; eax stores b
; esi stores a

call printGCDresults
pop esi
pop ebx
pop eax
jmp quitit


quitit:
ret
PickAProc endp


FindPrimes proc
;// description: 
;// receives: 
;// returns:
push ecx
push esi
push eax

mov esi, 2

i:
cmp primearray[esi], 1
	jne falseCase
push esi

mov eax, esi
	
	prime:
		add esi, eax
		
		cmp esi, 10000
			jg break
		mov primearray[esi], 0
		
	jmp prime
break:
	

pop esi

falseCase:

inc esi
cmp esi, 10000
	jle i

pop eax
pop esi
pop ecx
ret
FindPrimes endp

CountPrimes proc
; recieves n in EAX
; returns number of primes between 2 and n in EBX

push esi
mov ebx, 0
mov esi, 2 ;

n:
cmp primearray[esi], 1
	jne countContinue
	inc ebx

countContinue:
inc esi
cmp esi, eax
	jle n

pop esi

ret
CountPrimes endp

DisplayResults proc

.data
firstpart BYTE "There are ", 0h
secondpart BYTE " primes between 2 and n (n = ", 0h
thirdpart BYTE ")", newline, 0h
line BYTE "----------------------------------------------", newline, 0h
space2 BYTE "  ", 0h
space3 BYTE "   ", 0h
space4 BYTE "    ", 0h
space5 BYTE "     ", 0h
.code
push EAX
push ESI ;index var
push EBX ;used by CountPrimes

call CountPrimes ;get prime count in EBX

;-----------------------------
;writing header text

push edx
push eax

mov edx, OFFSET firstpart
call WriteString

movzx eax, bl
call WriteDec

mov edx, OFFSET secondpart
call WriteString

pop eax
call WriteDec

mov edx, OFFSET thirdpart
call WriteString

mov edx, OFFSET line
call WriteString

pop edx

;-----------------------------------
;looping over prime array

mov ebx, 0; count how many numbers written this line
mov esi, 2

n:
cmp primearray[esi], 1
	jne displayResultsContinue
	push eax
	mov eax, esi
	call WriteDec
	push edx

	cmp esi, 10
		jge not5
		mov edx, OFFSET space5
		jmp doneWithSpaces
	not5:
	cmp esi, 100
		jge not4
		mov edx, OFFSET space4
		jmp doneWithSpaces
	not4:
	cmp esi, 1000
		jge not3
		mov edx, OFFSET space3
		jmp doneWithSpaces
	not3:
	mov edx, OFFSET space2

	doneWithSpaces:
		call WriteString

	pop edx
	pop eax
	inc ebx
	cmp ebx, 7
	jne displayResultsContinue
	call CrLf
	mov ebx, 0
	

displayResultsContinue:

inc esi
cmp esi, eax
	jle n

cmp ebx, 0
 je noNewLine
 call CrLf
noNewLine:

pop EBX
pop ESI
pop EAX

ret
DisplayResults endp




InputN PROC
;// description: 
;// receives: lower bound in ebx, upper bound in eax
;// returns: n in EAX

.data
lowerboundstring byte "Please enter a number between ", 0
upperboundstring byte " and ", 0
finishingstring byte newLine, "==>    ", 0h
.code
push EDX
push esi

mov esi, eax

invalidInputN:
mov EDX, OFFSET lowerboundstring
call WriteString

mov eax, ebx
call WriteDec

mov EDX, OFFSET upperboundstring
call WriteString

mov eax, esi
call WriteDec

mov EDX, OFFSET finishingstring
call WriteString

call ReadInt ;reads to EAX

cmp eax, ebx
jb invalidInputN

cmp eax, esi
ja invalidInputN

pop esi
pop EDX
ret
InputN endp



gcd PROC
	; ebx is a
	; eax is b
	; CODE FROM GeeksForGeeks
	; if (a == 0)
    ;     return b;
    ; return findGCD(b % a, a);
    cmp ebx, 0
    je  basecase

    push eax
    mov edx, 0
    div ebx ; this sets eax to the div result, don't need. it sets edx to remainder, do need
	pop eax
	mov eax, ebx
    mov ebx, edx

    call gcd

basecase:
    ret
gcd ENDP


printGCDresults proc
.data
gcdheader BYTE "Number #1   Number #2    GCD      GCD Prime?", newline, 
			   "-------------------------------------------", newline, 0
yestext BYTE "Yes", newline, 0
notext BYTE "No", newline, 0
; 11, 12, 8
space12 BYTE "            ", 0
space11 BYTE "           ", 0
space10 BYTE "          ", 0
space9 BYTE "         ", 0
space8 BYTE "        ", 0
space7 BYTE "       ", 0
space6 BYTE "      ", 0

.code
; ebx stores the gcd
; eax stores b
; esi stores a

push edx

mov edx, OFFSET gcdheader
call WriteString

push eax
mov eax, esi
call WriteDec
pop eax

cmp esi, 10
	jge anot11
	mov edx, OFFSET space11
	jmp write_a
anot11:
cmp esi, 100
	jge anot10
	mov edx, OFFSET space10
	jmp write_a
anot10:
cmp esi, 1000
	jge anot9
	mov edx, OFFSET space9
	jmp write_a
anot9:
mov edx, OFFSET space8

write_a:
	call WriteString


call WriteDec

cmp eax, 10
	jge bnot12
	mov edx, OFFSET space12
	jmp write_b
bnot12:
cmp eax, 100
	jge bnot11
	mov edx, OFFSET space11
	jmp write_b
bnot11:
cmp eax, 1000
	jge bnot10
	mov edx, OFFSET space10
	jmp write_b
bnot10:
mov edx, OFFSET space9

write_b:
	call WriteString


push eax
mov eax, ebx
call WriteDec
pop eax

cmp ebx, 10
	jge gcdnot8
	mov edx, OFFSET space8
	jmp write_gcd
gcdnot8:
cmp ebx, 100
	jge gcdnot7
	mov edx, OFFSET space7
	jmp write_gcd
gcdnot7:
cmp ebx, 1000
	jge gcdnot6
	mov edx, OFFSET space6
	jmp write_gcd
gcdnot6:
mov edx, OFFSET space5

write_gcd:
	call WriteString

cmp primearray[ebx], 1
	jne gcdnotprime
	mov edx, OFFset yestext
	jmp gcdprime

gcdnotprime:
	mov edx, OFFSET notext
gcdprime:
	
call WriteString

pop edx


ret
printGCDresults endp



close proc
call ExitProcess
ret
close endp



displayMenu proc
;// description: displays the main menu and gets user input

;// receives: offset userOption in EBX
.data
MainMenu BYTE "Main Menu", newline,
			  "----------------------------------------------", newline,
			  "1. Display all primes between 2 and n (max of 10,000)", newline,
              "2. Euclid's Algorithm", newline,
              "3. Exit", newline,
              "Please make a selection ==>   ", 0h

.code
push EDX
 ;// puts edx on the stack
mov EDX, OFFSET MainMenu
call WriteString
call ReadDec
mov BYTE PTR[EBX], AL
 ;// EBX is a pointer to userOption, update the memory at the pointer to contain the users input from AL.
pop EDX
 ;// restores edx to what it was before the function ran
ret
displayMenu ENDP


clearRegs PROC 
;// description: clears all registers
;// receives: receives nothing
;// returns: nothing
;// requires: nothing
	
	mov EAX, 0h
	mov EBX, 0h
	mov ECX, 0h
	mov EDX, 0h
	mov ESI, 0h
	mov EDI, 0h

	ret 
clearRegs ENDP


END main
