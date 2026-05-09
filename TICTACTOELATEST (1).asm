.MODEL SMALL
.STACK 100H

.DATA

; ============================================================
; FEATURE 01 DATA: PLAYER SETUP
; ============================================================

titleMsg DB 10,13,'=== TIC TAC TOE PLAYER SETUP ===$'

p1Msg DB 10,13,'Enter Player 1 name: $'
p2Msg DB 10,13,'Enter Player 2 name: $'

emptyNameMsg DB 10,13,'Name cannot be empty. Please enter again.$'

symbolMsg DB 10,13,'Player 1, choose your symbol X or O: $'
invalidSymbolMsg DB 10,13,'Invalid choice. Please enter X or O only.$'

setupDoneMsg DB 10,13,10,13,'Player setup completed successfully!$'

p1NameShowMsg DB 10,13,'Player 1 name: $'
p2NameShowMsg DB 10,13,'Player 2 name: $'

p1ShowMsg DB 10,13,'Player 1 symbol: $'
p2ShowMsg DB 10,13,'Player 2 symbol: $'

player1Name DB 20, 0, 21 DUP('$')
player2Name DB 20, 0, 21 DUP('$')

player1Symbol DB ?
player2Symbol DB ?

; ============================================================
; FEATURE 02 DATA: TOSS SYSTEM
; ============================================================

tossMsg DB 10,13,10,13,'=== TOSS SYSTEM ===$'
tossChoiceMsg DB 10,13,'Player 1, choose Head or Tail (H/T): $'

invalidTossMsg DB 10,13,'Invalid choice. Please enter H or T only.$'

tossHeadMsg DB 10,13,'Toss result: HEAD$'
tossTailMsg DB 10,13,'Toss result: TAIL$'

p1FirstMsg DB 10,13,'Player 1 won the toss and will play first.$'
p2FirstMsg DB 10,13,'Player 2 won the toss and will play first.$'

turnShowMsg DB 10,13,'Current turn value: $'

tossChoice DB ?
tossResult DB ?
currentTurn DB ?

; ============================================================
; FEATURE 03 + 04 DATA: BOARD AND MOVE SYSTEM
; ============================================================

boardMsg DB 10,13,10,13,'=== TIC TAC TOE BOARD ===$'
lineMsg DB 10,13,'-----------$'

turnNameMsg DB 10,13,'Now its $'
turnEndMsg DB "'s turn$"
turnMsg DB 10,13,'Enter position (1-9): $'
invalidMoveMsg DB 10,13,'Invalid move. Try again.$'

board DB '1','2','3','4','5','6','7','8','9'
move DB ?

; ============================================================
; FEATURE 05 + 06 + 07 DATA
; ============================================================

winMsg DB 10,13,'Congratulations! Winner is: $'
drawMsg DB 10,13,'It is a DRAW!$'

p1ScoreMsg DB 10,13,'[Score] Player 1: $'
p2ScoreMsg DB 10,13,'[Score] Player 2: $'

restartPrompt DB 10,13,10,13,'Do you want to play again? (Y/N): $'
invalidRestartMsg DB 10,13,'Invalid choice. Please enter Y or N only.$'
gameOverMsg DB 10,13,'Thank you for playing!$'

p1Score DB 0
p2Score DB 0

winnerFound DB 0        ; 0 = no result, 1 = win, 2 = draw
winnerPlayer DB 0       ; 1 = player 1 won, 2 = player 2 won


.CODE

; ============================================================
; MACRO: PRINT ONE CHARACTER
; ============================================================

printChar MACRO charValue
    MOV DL, charValue
    MOV AH, 2
    INT 21H
ENDM

; ============================================================
; MACRO: PRINT NEW LINE
; ============================================================

newLine MACRO
    MOV DL, 10
    MOV AH, 2
    INT 21H

    MOV DL, 13
    MOV AH, 2
    INT 21H
ENDM


MAIN PROC

    MOV AX, @DATA
    MOV DS, AX

    CALL PlayerSetup

StartNewRound:

    CALL ResetBoard
    CALL TossSystem
    CALL DisplayBoard
    CALL GameLoop

    CALL ShowResult
    CALL UpdateAndShowScore
    CALL RestartGame

    CMP AL, 1
    JE StartNewRound

    LEA DX, gameOverMsg
    CALL PrintString

    MOV AX, 4C00H
    INT 21H

MAIN ENDP


; ============================================================
; COMMON PROCEDURE: PRINT STRING
; input: DX = string address ending with $
; ============================================================

PrintString PROC
    MOV AH, 9
    INT 21H
    RET
PrintString ENDP


; ============================================================
; COMMON PROCEDURE: PRINT NUMBER 0-99
; input: AL = number
; ============================================================

PrintNumber PROC
    MOV AH, 0
    MOV BL, 10
    DIV BL              ; AL = quotient, AH = remainder

    CMP AL, 0
    JE PrintOnesOnly

    MOV CL, AH
    MOV DL, AL
    ADD DL, 30H
    MOV AH, 2
    INT 21H

    MOV DL, CL
    ADD DL, 30H
    MOV AH, 2
    INT 21H
    RET

PrintOnesOnly:
    MOV DL, AH
    ADD DL, 30H
    MOV AH, 2
    INT 21H
    RET
PrintNumber ENDP


; ============================================================
; FEATURE 01: PLAYER SETUP
; ============================================================

PlayerSetup PROC

    LEA DX, titleMsg
    CALL PrintString

InputP1Name:

    LEA DX, p1Msg
    CALL PrintString

    LEA DX, player1Name
    MOV AH, 0AH
    INT 21H

    LEA SI, player1Name
    MOV BL, [SI+1]

    CMP BL, 0
    JE EmptyP1Name

    MOV BH, 0
    MOV BYTE PTR [SI+BX+2], '$'

    JMP InputP2Name

EmptyP1Name:

    LEA DX, emptyNameMsg
    CALL PrintString
    JMP InputP1Name


InputP2Name:

    LEA DX, p2Msg
    CALL PrintString

    LEA DX, player2Name
    MOV AH, 0AH
    INT 21H

    LEA SI, player2Name
    MOV BL, [SI+1]

    CMP BL, 0
    JE EmptyP2Name

    MOV BH, 0
    MOV BYTE PTR [SI+BX+2], '$'

    JMP AskSymbol

EmptyP2Name:

    LEA DX, emptyNameMsg
    CALL PrintString
    JMP InputP2Name


AskSymbol:

    LEA DX, symbolMsg
    CALL PrintString

    MOV AH, 1
    INT 21H

    CMP AL, 'X'
    JE SetX

    CMP AL, 'x'
    JE SetX

    CMP AL, 'O'
    JE SetO

    CMP AL, 'o'
    JE SetO

    LEA DX, invalidSymbolMsg
    CALL PrintString
    JMP AskSymbol

SetX:

    MOV player1Symbol, 'X'
    MOV player2Symbol, 'O'
    JMP SetupComplete

SetO:

    MOV player1Symbol, 'O'
    MOV player2Symbol, 'X'
    JMP SetupComplete


SetupComplete:

    LEA DX, setupDoneMsg
    CALL PrintString

    LEA DX, p1NameShowMsg
    CALL PrintString

    LEA DX, player1Name+2
    CALL PrintString

    LEA DX, p2NameShowMsg
    CALL PrintString

    LEA DX, player2Name+2
    CALL PrintString

    LEA DX, p1ShowMsg
    CALL PrintString

    MOV DL, player1Symbol
    MOV AH, 2
    INT 21H

    LEA DX, p2ShowMsg
    CALL PrintString

    MOV DL, player2Symbol
    MOV AH, 2
    INT 21H

    RET

PlayerSetup ENDP


; ============================================================
; FEATURE 02: TOSS SYSTEM
; ============================================================

TossSystem PROC

    LEA DX, tossMsg
    CALL PrintString

AskTossChoice:

    LEA DX, tossChoiceMsg
    CALL PrintString

    MOV AH, 1
    INT 21H

    CMP AL, 'H'
    JE SaveHead

    CMP AL, 'h'
    JE SaveHead

    CMP AL, 'T'
    JE SaveTail

    CMP AL, 't'
    JE SaveTail

    LEA DX, invalidTossMsg
    CALL PrintString
    JMP AskTossChoice

SaveHead:

    MOV tossChoice, 'H'
    JMP GenerateToss

SaveTail:

    MOV tossChoice, 'T'
    JMP GenerateToss


GenerateToss:

    MOV AH, 2CH
    INT 21H

    MOV AL, DL
    AND AL, 1

    CMP AL, 0
    JE TossIsHead

TossIsTail:

    MOV tossResult, 'T'

    LEA DX, tossTailMsg
    CALL PrintString

    JMP CheckTossWinner

TossIsHead:

    MOV tossResult, 'H'

    LEA DX, tossHeadMsg
    CALL PrintString

CheckTossWinner:

    MOV AL, tossChoice
    CMP AL, tossResult
    JE Player1Starts

Player2Starts:

    MOV currentTurn, 2

    LEA DX, p2FirstMsg
    CALL PrintString

    JMP ShowCurrentTurn

Player1Starts:

    MOV currentTurn, 1

    LEA DX, p1FirstMsg
    CALL PrintString

ShowCurrentTurn:

    LEA DX, turnShowMsg
    CALL PrintString

    MOV DL, currentTurn
    ADD DL, 30H

    MOV AH, 2
    INT 21H

    RET

TossSystem ENDP


; ============================================================
; FEATURE 03: RESET BOARD
; ============================================================

ResetBoard PROC

    MOV board[0], '1'
    MOV board[1], '2'
    MOV board[2], '3'
    MOV board[3], '4'
    MOV board[4], '5'
    MOV board[5], '6'
    MOV board[6], '7'
    MOV board[7], '8'
    MOV board[8], '9'

    MOV winnerFound, 0
    MOV winnerPlayer, 0

    RET

ResetBoard ENDP


; ============================================================
; FEATURE 03: DISPLAY BOARD
; ============================================================

DisplayBoard PROC

    LEA DX, boardMsg
    CALL PrintString

    newLine

    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, board[0]
    MOV AH, 2
    INT 21H
    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, '|'
    MOV AH, 2
    INT 21H
    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, board[1]
    MOV AH, 2
    INT 21H
    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, '|'
    MOV AH, 2
    INT 21H
    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, board[2]
    MOV AH, 2
    INT 21H

    LEA DX, lineMsg
    CALL PrintString

    newLine

    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, board[3]
    MOV AH, 2
    INT 21H
    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, '|'
    MOV AH, 2
    INT 21H
    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, board[4]
    MOV AH, 2
    INT 21H
    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, '|'
    MOV AH, 2
    INT 21H
    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, board[5]
    MOV AH, 2
    INT 21H

    LEA DX, lineMsg
    CALL PrintString

    newLine

    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, board[6]
    MOV AH, 2
    INT 21H
    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, '|'
    MOV AH, 2
    INT 21H
    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, board[7]
    MOV AH, 2
    INT 21H
    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, '|'
    MOV AH, 2
    INT 21H
    MOV DL, ' '
    MOV AH, 2
    INT 21H
    MOV DL, board[8]
    MOV AH, 2
    INT 21H

    newLine

    RET

DisplayBoard ENDP


; ============================================================
; FEATURE 04: TURN BASED MOVE SYSTEM
; ============================================================

GameLoop PROC

GameStart:

    CMP currentTurn, 1
    JE Player1Move

    JMP Player2Move


Player1Move:

    LEA DX, turnNameMsg
    CALL PrintString

    LEA DX, player1Name+2
    CALL PrintString

    LEA DX, turnEndMsg
    CALL PrintString

    LEA DX, turnMsg
    CALL PrintString

    MOV AH, 1
    INT 21H

    MOV move, AL
    SUB move, 48                                         

    CMP move, 1
    JL InvalidMove

    CMP move, 9
    JG InvalidMove

    MOV AL, move
    DEC AL
    MOV AH, 0
    MOV SI, AX

    CMP board[SI], 'X'
    JE InvalidMove

    CMP board[SI], 'O'
    JE InvalidMove

    MOV AL, player1Symbol
    MOV board[SI], AL

    CALL DisplayBoard
    CALL CheckWinDraw

    CMP winnerFound, 0
    JNE GameFinished

    MOV currentTurn, 2
    JMP GameStart


Player2Move:

    LEA DX, turnNameMsg
    CALL PrintString

    LEA DX, player2Name+2
    CALL PrintString

    LEA DX, turnEndMsg
    CALL PrintString

    LEA DX, turnMsg
    CALL PrintString

    MOV AH, 1
    INT 21H

    MOV move, AL
    SUB move, 48

    CMP move, 1
    JL InvalidMove

    CMP move, 9
    JG InvalidMove

    MOV AL, move
    DEC AL
    MOV AH, 0
    MOV SI, AX

    CMP board[SI], 'X'   
    JE InvalidMove

    CMP board[SI], 'O'
    JE InvalidMove

    MOV AL, player2Symbol
    MOV board[SI], AL

    CALL DisplayBoard
    CALL CheckWinDraw

    CMP winnerFound, 0
    JNE GameFinished

    MOV currentTurn, 1
    JMP GameStart


InvalidMove:

    LEA DX, invalidMoveMsg
    CALL PrintString
    JMP GameStart


GameFinished:

    RET

GameLoop ENDP


; ============================================================
; FEATURE 05: WIN/DRAW DETECTION
; winnerFound = 1 means win, 2 means draw, 0 means continue
; ============================================================

CheckWinDraw PROC

    MOV winnerFound, 0
    MOV winnerPlayer, 0

    MOV AL, board[0]
    CMP AL, board[1]
    JNE CheckRow2
    CMP AL, board[2]
    JE FoundWinner

CheckRow2:
    MOV AL, board[3]
    CMP AL, board[4]
    JNE CheckRow3
    CMP AL, board[5]
    JE FoundWinner

CheckRow3:
    MOV AL, board[6]
    CMP AL, board[7]
    JNE CheckCol1
    CMP AL, board[8]
    JE FoundWinner

CheckCol1:
    MOV AL, board[0]
    CMP AL, board[3]
    JNE CheckCol2
    CMP AL, board[6]
    JE FoundWinner

CheckCol2:
    MOV AL, board[1]
    CMP AL, board[4]
    JNE CheckCol3
    CMP AL, board[7]
    JE FoundWinner

CheckCol3:
    MOV AL, board[2]
    CMP AL, board[5]
    JNE CheckDiag1
    CMP AL, board[8]
    JE FoundWinner

CheckDiag1:
    MOV AL, board[0]
    CMP AL, board[4]
    JNE CheckDiag2
    CMP AL, board[8]
    JE FoundWinner

CheckDiag2:
    MOV AL, board[2]
    CMP AL, board[4]
    JNE CheckForDraw
    CMP AL, board[6]
    JE FoundWinner

CheckForDraw:

    MOV CX, 9
    MOV SI, 0

DrawLoop:

    MOV AL, board[SI]

    CMP AL, '1'
    JB DrawNext

    CMP AL, '9'
    JBE NoDrawYet

DrawNext:

    INC SI
    LOOP DrawLoop

    MOV winnerFound, 2
    RET

FoundWinner:

    MOV winnerFound, 1

    CMP currentTurn, 1
    JE StoreP1Winner

    MOV winnerPlayer, 2
    RET

StoreP1Winner:

    MOV winnerPlayer, 1
    RET

NoDrawYet:

    MOV winnerFound, 0
    RET

CheckWinDraw ENDP


; ============================================================
; FEATURE 05: SHOW RESULT
; ============================================================

ShowResult PROC

    CMP winnerFound, 2
    JE ShowDrawResult

    CMP winnerFound, 1
    JE ShowWinResult

    RET

ShowDrawResult:

    LEA DX, drawMsg
    CALL PrintString
    RET

ShowWinResult:

    LEA DX, winMsg
    CALL PrintString

    CMP winnerPlayer, 1
    JE ShowP1Winner

    LEA DX, player2Name+2
    CALL PrintString
    RET

ShowP1Winner:

    LEA DX, player1Name+2
    CALL PrintString
    RET

ShowResult ENDP


; ============================================================
; FEATURE 06: SCORE UPDATE AND DISPLAY
; ============================================================

UpdateAndShowScore PROC

    CMP winnerFound, 2
    JE ShowScores

    CMP winnerPlayer, 1
    JE AddP1Score

    CMP winnerPlayer, 2
    JE AddP2Score

    JMP ShowScores

AddP1Score:

    INC p1Score
    JMP ShowScores

AddP2Score:

    INC p2Score

ShowScores:

    LEA DX, p1ScoreMsg
    CALL PrintString

    MOV AL, p1Score
    CALL PrintNumber

    LEA DX, p2ScoreMsg
    CALL PrintString

    MOV AL, p2Score
    CALL PrintNumber

    RET

UpdateAndShowScore ENDP


; ============================================================
; FEATURE 07: RESTART OPTION
; returns AL = 1 if restart, AL = 0 if exit
; ============================================================

RestartGame PROC

AskRestart:

    LEA DX, restartPrompt
    CALL PrintString

    MOV AH, 1
    INT 21H

    CMP AL, 'Y'
    JE RestartYes

    CMP AL, 'y'
    JE RestartYes

    CMP AL, 'N'
    JE RestartNo

    CMP AL, 'n'
    JE RestartNo

    LEA DX, invalidRestartMsg
    CALL PrintString

    JMP AskRestart

RestartYes:

    MOV AL, 1
    RET

RestartNo:

    MOV AL, 0
    RET

RestartGame ENDP


END MAIN
