; ============================================================================
; x86 Assembly English Typing Speed Trainer (MASM, Win32, Irvine32)
; Easy-to-Explain Version (4 PROCs)
;
; Modes:
;   1. Word Practice            (7 random words from 20-word pool)
;   2. Short Sentence Practice  (5 random sentences from 16-sentence pool)
;   3. Demo                     (1 fixed short sentence)
; ============================================================================

INCLUDE Irvine32.inc

; ----------------------------------------------------------------------------
; Constants
; ----------------------------------------------------------------------------
GOAL_CPM        = 300
WORD_ROUNDS     = 7
SENT_ROUNDS     = 5
MAX_ROUNDS      = 7
WORD_POOL_CNT   = 20
SENT_POOL_CNT   = 16
MAX_INPUT_LEN   = 70

; Console layout coordinates
BOX_LEFT_COL    = 2
TEXT_START_COL  = 4
TARGET_ROW      = 5
INPUT_ROW       = 7
DIFF_ROW        = 11

; Color attributes (foreground + background * 16)
COLOR_DEFAULT   = 7         ; lightGray on black
COLOR_TITLE     = 11        ; lightCyan on black
COLOR_TARGET    = 15        ; white on black
COLOR_TARGETBAR = 31        ; white on blue (Hancom-style highlight bar)
COLOR_LABEL     = 14        ; yellow on black
COLOR_CORRECT   = 10        ; lightGreen on black
COLOR_WRONG     = 79        ; white on red
COLOR_PASS      = 10        ; lightGreen on black
COLOR_FAIL      = 12        ; lightRed on black

; ----------------------------------------------------------------------------
; Chapter 10: Structure (stores each round's score)
; ----------------------------------------------------------------------------
RoundRecord STRUCT
    cpm         DWORD ?
    accuracy    DWORD ?
    correctCnt  DWORD ?
    totalCnt    DWORD ?
    elapsedMs   DWORD ?
RoundRecord ENDS

; ----------------------------------------------------------------------------
; Chapter 10: Macros (clean color & cursor-positioned printing)
; ----------------------------------------------------------------------------
mSetColor MACRO colorAttr
    push eax
    mov eax, colorAttr
    call SetTextColor
    pop eax
ENDM

mWriteAt MACRO col, row, strOffset
    push edx
    mov dl, col
    mov dh, row
    call Gotoxy
    mov edx, strOffset
    call WriteString
    pop edx
ENDM

; ----------------------------------------------------------------------------
; Chapter 8: Procedure Prototypes
; ----------------------------------------------------------------------------
RunMode             PROTO, modeType:DWORD
PlayRound           PROTO, roundNum:DWORD, totalRounds:DWORD, targetPtr:DWORD, modeType:DWORD
ShowFinalSummary    PROTO, totalRounds:DWORD

; ----------------------------------------------------------------------------
; Data Segment
; ----------------------------------------------------------------------------
.data
    ; Menu UI
    menuTitle       BYTE "======================================================",0Dh,0Ah
                    BYTE "     x86 Assembly English Typing Speed Trainer",0Dh,0Ah
                    BYTE "            Target Goal: 300+ CPM (PASS)",0Dh,0Ah
                    BYTE "======================================================",0Dh,0Ah,0
    menuOptions     BYTE "  1. Word Practice            (7 random words)",0Dh,0Ah
                    BYTE "  2. Short Sentence Practice  (5 random sentences)",0Dh,0Ah
                    BYTE "  3. Demo (1 fixed short sentence)",0Dh,0Ah
                    BYTE "  4. Exit",0Dh,0Ah,0Dh,0Ah
                    BYTE "  Select menu (1-4): ",0
    menuInvalid     BYTE "  Please press 1, 2, 3, or 4.",0

    ; In-game UI
    gameHeader      BYTE "=== x86 Assembly Typing Trainer (Goal: 300 CPM) ===",0
    modeWordLabel   BYTE "Mode: Word Practice       Round: ",0
    modeSentLabel   BYTE "Mode: Short Sentence      Round: ",0
    modeDemoLabel   BYTE "Mode: Demo                Round: ",0
    slashText       BYTE " / ",0
    enterHintText   BYTE "     (Type and press ENTER)",0

    boxTopTarget    BYTE "+--[ TARGET ]--------------------------------------------------------------+",0
    boxMidEmpty     BYTE "|                                                                          |",0
    boxMidInput     BYTE "+--[ INPUT  ]--------------------------------------------------------------+",0
    boxBottom       BYTE "+--------------------------------------------------------------------------+",0
    targetBarFill   BYTE "                                                                          ",0

    diffLabel       BYTE "Check (Green=OK, Red=Wrong):",0
    roundDoneMsg    BYTE "Round Complete!  CPM: ",0
    accLabel        BYTE "   Accuracy: ",0
    percentLabel    BYTE "%   (Press any key...)",0

    ; Final summary UI
    sumTitle        BYTE "======================================================",0Dh,0Ah
                    BYTE "                   FINAL RESULT",0Dh,0Ah
                    BYTE "======================================================",0Dh,0Ah,0
    sumColHead      BYTE "  Round   |   CPM   |  Accuracy  |  Correct / Total",0Dh,0Ah
                    BYTE "  --------+---------+------------+------------------",0Dh,0Ah,0
    sumHash         BYTE "#",0
    sumPipe         BYTE "|",0
    sumDiv          BYTE " / ",0
    sumLine         BYTE "  ---------------------------------------------------",0
    sumAvgCpm       BYTE "  Overall CPM      : ",0
    sumAvgAcc       BYTE "  Overall Accuracy : ",0
    passBanner      BYTE "  >>> PASS! Overall 300+ CPM achieved! <<<",0
    failBanner      BYTE "  >>> FAIL! Under 300 CPM - Keep practicing! <<<",0
    pressAnyMenu    BYTE "  Press any key to return to menu...",0

    ; Word pool (20 words)
    w0              BYTE "assembly",0
    w1              BYTE "register",0
    w2              BYTE "keyboard",0
    w3              BYTE "processor",0
    w4              BYTE "memory",0
    w5              BYTE "practice",0
    w6              BYTE "compiler",0
    w7              BYTE "pointer",0
    w8              BYTE "function",0
    w9              BYTE "algorithm",0
    w10             BYTE "computer",0
    w11             BYTE "variable",0
    w12             BYTE "hardware",0
    w13             BYTE "software",0
    w14             BYTE "terminal",0
    w15             BYTE "database",0
    w16             BYTE "protocol",0
    w17             BYTE "debugger",0
    w18             BYTE "looping",0
    w19             BYTE "student",0

    wordPtrs        DWORD OFFSET w0, OFFSET w1, OFFSET w2, OFFSET w3, OFFSET w4
                    DWORD OFFSET w5, OFFSET w6, OFFSET w7, OFFSET w8, OFFSET w9
                    DWORD OFFSET w10, OFFSET w11, OFFSET w12, OFFSET w13, OFFSET w14
                    DWORD OFFSET w15, OFFSET w16, OFFSET w17, OFFSET w18, OFFSET w19

    ; Short sentence pool (16 sentences)
    s0              BYTE "Genius must be born, and never can be taught.",0
    s1              BYTE "Empty vessels make the most sound.",0
    s2              BYTE "Most people judge men only by their success or their good fortune.",0
    s3              BYTE "Put yourself in someone's shoes.",0
    s4              BYTE "Practice makes perfect in assembly language.",0
    s5              BYTE "Actions speak louder than words.",0
    s6              BYTE "Knowledge is power when you apply it well.",0
    s7              BYTE "Every great journey begins with a single step.",0
    s8              BYTE "Time waits for no one, so use it wisely.",0
    s9              BYTE "Where there is a will, there is a way.",0
    s10             BYTE "Honesty is always the best policy in life.",0
    s11             BYTE "Better late than never, but never late is better.",0
    s12             BYTE "Do not put off until tomorrow what you can do today.",0
    s13             BYTE "Success comes to those who never stop trying.",0
    s14             BYTE "A rolling stone gathers no moss along the road.",0
    s15             BYTE "Small daily improvements lead to stunning results.",0

    sentPtrs        DWORD OFFSET s0, OFFSET s1, OFFSET s2, OFFSET s3
                    DWORD OFFSET s4, OFFSET s5, OFFSET s6, OFFSET s7
                    DWORD OFFSET s8, OFFSET s9, OFFSET s10, OFFSET s11
                    DWORD OFFSET s12, OFFSET s13, OFFSET s14, OFFSET s15

    demoSentence    BYTE "Practice makes perfect.",0

    ; Runtime buffers
    usedFlags       BYTE WORD_POOL_CNT DUP(0)
    userInput       BYTE MAX_INPUT_LEN + 2 DUP(0)
    records         RoundRecord MAX_ROUNDS DUP(<>)

; ----------------------------------------------------------------------------
; Code Segment
; ----------------------------------------------------------------------------
.code
main PROC
    call Randomize

MenuLoop:
    mSetColor COLOR_DEFAULT
    call Clrscr

    mSetColor COLOR_TITLE
    mWriteAt 2, 2, OFFSET menuTitle

    mSetColor COLOR_TARGET
    mWriteAt 0, 7, OFFSET menuOptions

WaitChoice:
    call ReadChar
    cmp al, '1'
    je StartWords
    cmp al, '2'
    je StartSentences
    cmp al, '3'
    je StartDemo
    cmp al, '4'
    je ExitProgram

    mSetColor COLOR_FAIL
    mWriteAt 0, 13, OFFSET menuInvalid
    jmp WaitChoice

StartWords:
    INVOKE RunMode, 1
    jmp MenuLoop

StartSentences:
    INVOKE RunMode, 2
    jmp MenuLoop

StartDemo:
    INVOKE RunMode, 3
    jmp MenuLoop

ExitProgram:
    mSetColor COLOR_DEFAULT
    call Clrscr
    exit
main ENDP

; ============================================================================
; RunMode
; modeType=1: Word, modeType=2: Short Sentence, modeType=3: Demo
; ============================================================================
RunMode PROC USES eax ebx ecx edx esi edi,
    modeType:DWORD
    LOCAL totalRounds:DWORD
    LOCAL poolSize:DWORD
    LOCAL poolPtr:DWORD
    LOCAL curRound:DWORD
    LOCAL pickedIdx:DWORD

    ; Reset duplicate-check flags
    mov ecx, WORD_POOL_CNT
    mov edi, OFFSET usedFlags
    xor al, al
ClearFlags:
    mov BYTE PTR [edi], al
    inc edi
    loop ClearFlags

    ; Select round count and string pool
    cmp modeType, 1
    jne CheckSentenceMode
    mov totalRounds, WORD_ROUNDS
    mov poolSize, WORD_POOL_CNT
    mov poolPtr, OFFSET wordPtrs
    jmp BeginRounds

CheckSentenceMode:
    cmp modeType, 2
    jne SetupDemoMode
    mov totalRounds, SENT_ROUNDS
    mov poolSize, SENT_POOL_CNT
    mov poolPtr, OFFSET sentPtrs
    jmp BeginRounds

SetupDemoMode:
    mov totalRounds, 1

BeginRounds:
    mov curRound, 0

RoundLoop:
    mov eax, curRound
    cmp eax, totalRounds
    jge AllRoundsDone

    cmp modeType, 3
    jne PickPoolItem
    mov ebx, OFFSET demoSentence
    jmp LaunchRound

PickPoolItem:
    mov eax, poolSize
    call RandomRange
    mov pickedIdx, eax

    ; Skip if already picked in this session
    mov esi, OFFSET usedFlags
    add esi, eax
    cmp BYTE PTR [esi], 1
    je PickPoolItem
    mov BYTE PTR [esi], 1

    ; Fetch pointer: poolPtr[pickedIdx * 4]
    mov eax, pickedIdx
    shl eax, 2
    mov esi, poolPtr
    add esi, eax
    mov ebx, DWORD PTR [esi]

LaunchRound:
    INVOKE PlayRound, curRound, totalRounds, ebx, modeType
    inc curRound
    jmp RoundLoop

AllRoundsDone:
    INVOKE ShowFinalSummary, totalRounds
    ret
RunMode ENDP

; ============================================================================
; PlayRound
; Shows target string in a blue bar, reads one line via ReadString, measures
; elapsed time, prints color-coded diff (green/red), and saves RoundRecord.
; ============================================================================
PlayRound PROC USES eax ebx ecx edx esi edi,
    roundNum:DWORD, totalRounds:DWORD, targetPtr:DWORD, modeType:DWORD
    LOCAL targetLen:DWORD
    LOCAL typedLen:DWORD
    LOCAL startTime:DWORD
    LOCAL elapsedMs:DWORD
    LOCAL correctCnt:DWORD
    LOCAL scoreTotal:DWORD
    LOCAL cpmVal:DWORD
    LOCAL accVal:DWORD
    LOCAL idx:DWORD

    ; Step 1: Compute target string length (scan until NULL)
    mov esi, targetPtr
    xor eax, eax
CalcLenLoop:
    cmp BYTE PTR [esi], 0
    je CalcLenDone
    inc esi
    inc eax
    jmp CalcLenLoop
CalcLenDone:
    mov targetLen, eax

    ; Step 2: Draw header and Target/Input frame
    mSetColor COLOR_DEFAULT
    call Clrscr

    mSetColor COLOR_TITLE
    mWriteAt 4, 1, OFFSET gameHeader

    mSetColor COLOR_DEFAULT
    mov dl, 4
    mov dh, 2
    call Gotoxy
    cmp modeType, 1
    je PrintWordLabel
    cmp modeType, 2
    je PrintSentLabel
    mov edx, OFFSET modeDemoLabel
    jmp PrintModeHeader
PrintWordLabel:
    mov edx, OFFSET modeWordLabel
    jmp PrintModeHeader
PrintSentLabel:
    mov edx, OFFSET modeSentLabel
PrintModeHeader:
    call WriteString
    mov eax, roundNum
    inc eax
    call WriteDec
    mov edx, OFFSET slashText
    call WriteString
    mov eax, totalRounds
    call WriteDec
    mov edx, OFFSET enterHintText
    call WriteString

    mSetColor COLOR_TITLE
    mWriteAt BOX_LEFT_COL, 4, OFFSET boxTopTarget
    mWriteAt BOX_LEFT_COL, 5, OFFSET boxMidEmpty
    mSetColor COLOR_LABEL
    mWriteAt BOX_LEFT_COL, 6, OFFSET boxMidInput
    mWriteAt BOX_LEFT_COL, 7, OFFSET boxMidEmpty
    mWriteAt BOX_LEFT_COL, 8, OFFSET boxBottom

    mSetColor COLOR_TARGETBAR
    mWriteAt 3, TARGET_ROW, OFFSET targetBarFill
    mWriteAt TEXT_START_COL, TARGET_ROW, targetPtr

    ; Step 3: Read user input line and measure elapsed milliseconds
    mSetColor COLOR_TARGET
    mov dl, TEXT_START_COL
    mov dh, INPUT_ROW
    call Gotoxy

    call GetMseconds
    mov startTime, eax

    mov edx, OFFSET userInput
    mov ecx, MAX_INPUT_LEN
    call ReadString
    mov typedLen, eax

    call GetMseconds
    ; GetMseconds is milliseconds since midnight. Fix one midnight rollover.
    cmp eax, startTime
    jae SameDay
    add eax, 86400000
SameDay:
    sub eax, startTime
    cmp eax, 1
    jae ValidElapsed
    mov eax, 1              ; Guard against divide-by-zero
ValidElapsed:
    mov elapsedMs, eax

    ; Count the longer string: extra characters are errors too.
    mov eax, targetLen
    cmp eax, typedLen
    jae SaveTotal
    mov eax, typedLen
SaveTotal:
    mov scoreTotal, eax

    ; Step 4: Compare char-by-char and display color-coded check line
    mSetColor COLOR_DEFAULT
    mWriteAt 4, 10, OFFSET diffLabel

    mov dl, TEXT_START_COL
    mov dh, DIFF_ROW
    call Gotoxy

    mov esi, targetPtr
    mov edi, OFFSET userInput
    mov idx, 0
    mov correctCnt, 0

CheckLoop:
    mov eax, idx
    cmp eax, scoreTotal
    jge CheckDone

    cmp eax, targetLen
    jae CharExtra
    cmp eax, typedLen
    jae CharMissing

    mov al, BYTE PTR [edi]
    cmp al, BYTE PTR [esi]
    jne CharWrong

    ; Matched character -> Green
    inc correctCnt
    mSetColor COLOR_CORRECT
    call WriteChar
    jmp NextChar

CharWrong:
    ; Wrong character -> Red highlight
    mSetColor COLOR_WRONG
    call WriteChar
    jmp NextChar

CharExtra:
    ; The target has ended, but the user typed more characters.
    mov al, BYTE PTR [edi]
    mSetColor COLOR_WRONG
    call WriteChar
    jmp NextChar

CharMissing:
    ; User typed fewer chars than target -> Red underscore
    mSetColor COLOR_WRONG
    mov al, '_'
    call WriteChar

NextChar:
    inc esi
    inc edi
    inc idx
    jmp CheckLoop

CheckDone:
    mSetColor COLOR_DEFAULT

    ; Step 5: Compute Accuracy (%) and CPM using 32-bit MUL / DIV
    mov eax, correctCnt
    mov ecx, 100
    mul ecx
    div scoreTotal
    mov accVal, eax

    mov eax, correctCnt
    mov ecx, 60000
    mul ecx
    div elapsedMs
    mov cpmVal, eax

    ; Save into records[roundNum]
    mov eax, roundNum
    imul eax, SIZEOF RoundRecord
    mov esi, OFFSET records
    add esi, eax
    mov ebx, cpmVal
    mov (RoundRecord PTR [esi]).cpm, ebx
    mov ebx, accVal
    mov (RoundRecord PTR [esi]).accuracy, ebx
    mov ebx, correctCnt
    mov (RoundRecord PTR [esi]).correctCnt, ebx
    mov ebx, scoreTotal
    mov (RoundRecord PTR [esi]).totalCnt, ebx
    mov ebx, elapsedMs
    mov (RoundRecord PTR [esi]).elapsedMs, ebx

    ; Display round result
    mSetColor COLOR_LABEL
    mWriteAt 4, 14, OFFSET roundDoneMsg
    mov eax, cpmVal
    call WriteDec
    mov edx, OFFSET accLabel
    call WriteString
    mov eax, accVal
    call WriteDec
    mov edx, OFFSET percentLabel
    call WriteString

    call ReadChar
    ret
PlayRound ENDP

; ============================================================================
; ShowFinalSummary
; Prints round table, overall CPM & accuracy, and 300 CPM verdict.
; ============================================================================
ShowFinalSummary PROC USES eax ebx ecx edx esi,
    totalRounds:DWORD
    LOCAL sumCorrect:DWORD
    LOCAL sumTotal:DWORD
    LOCAL sumTime:DWORD
    LOCAL finalCpm:DWORD
    LOCAL finalAcc:DWORD
    LOCAL idx:DWORD
    LOCAL curRow:BYTE

    mSetColor COLOR_DEFAULT
    call Clrscr

    mSetColor COLOR_TITLE
    mWriteAt 2, 1, OFFSET sumTitle

    mSetColor COLOR_TARGET
    mWriteAt 0, 5, OFFSET sumColHead

    mov sumCorrect, 0
    mov sumTotal, 0
    mov sumTime, 0
    mov idx, 0
    mov curRow, 7

PrintRecLoop:
    mov eax, idx
    cmp eax, totalRounds
    jge PrintTotals

    imul eax, SIZEOF RoundRecord
    mov esi, OFFSET records
    add esi, eax

    mWriteAt 4, curRow, OFFSET sumHash
    mov eax, idx
    inc eax
    call WriteDec

    mWriteAt 10, curRow, OFFSET sumPipe
    mov dl, 13
    mov dh, curRow
    call Gotoxy
    mov eax, (RoundRecord PTR [esi]).cpm
    call WriteDec

    mWriteAt 20, curRow, OFFSET sumPipe
    mov dl, 24
    mov dh, curRow
    call Gotoxy
    mov eax, (RoundRecord PTR [esi]).accuracy
    call WriteDec
    mov al, '%'
    call WriteChar

    mWriteAt 33, curRow, OFFSET sumPipe
    mov dl, 38
    mov dh, curRow
    call Gotoxy
    mov eax, (RoundRecord PTR [esi]).correctCnt
    add sumCorrect, eax
    call WriteDec
    mov edx, OFFSET sumDiv
    call WriteString
    mov eax, (RoundRecord PTR [esi]).totalCnt
    add sumTotal, eax
    call WriteDec
    mov eax, (RoundRecord PTR [esi]).elapsedMs
    add sumTime, eax

    inc idx
    inc curRow
    jmp PrintRecLoop

PrintTotals:
    mWriteAt 0, curRow, OFFSET sumLine
    add curRow, 2

    ; Each completed round records >=1 ms and >=1 target character.
    mov eax, sumCorrect
    mov ecx, 60000
    mul ecx
    div sumTime
    mov finalCpm, eax

    mov eax, sumCorrect
    mov ecx, 100
    mul ecx
    div sumTotal
    mov finalAcc, eax

    mSetColor COLOR_LABEL
    mWriteAt 0, curRow, OFFSET sumAvgCpm
    mov eax, finalCpm
    call WriteDec
    inc curRow

    mWriteAt 0, curRow, OFFSET sumAvgAcc
    mov eax, finalAcc
    call WriteDec
    mov al, '%'
    call WriteChar
    add curRow, 2

    mov eax, finalCpm
    cmp eax, GOAL_CPM
    jl ShowFailBanner

    mSetColor COLOR_PASS
    mWriteAt 0, curRow, OFFSET passBanner
    jmp AfterBanner

ShowFailBanner:
    mSetColor COLOR_FAIL
    mWriteAt 0, curRow, OFFSET failBanner

AfterBanner:
    add curRow, 2
    mSetColor COLOR_DEFAULT
    mWriteAt 0, curRow, OFFSET pressAnyMenu
    call ReadChar
    ret
ShowFinalSummary ENDP

END main
