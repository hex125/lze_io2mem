;------------------------------------------------------------------------------
; lze decorder for SHARP X1(I/O to memory) by hex125(293) version 20250316
;------------------------------------------------------------------------------
;in	HL	展開先(RAM)
;------------------------------------------------------------------------------
;use	BC	lzeデータ先頭(VRAM)
;	A	bit command
;	D	bit command len
;	E	-
;	E'	カウンタ
;	HL'	計算用
;------------------------------------------------------------------------------
;(example)
;	LD	BC, LZEDATA+4
;	LD	HL, EXTRACTAREA
;	CALL	LZE_DECODE_IO2MEM
;
;------------------------------------------------------------------------------
LZE_DECODE_IO2MEM:
	LD	IY, DECODE01	;
	LD	IXH, 1		; 11	初期値
;------------------------------------------------------------------------------
WRITEDATA:
	; 1:1バイトの未圧縮のデータを書き込む
	INI			; 16
	INC	B		;  4	20
	INC	BC		;  6	26

;------------------------------------------------------------------------------
DECODE01:
	DEC	IXH		;  8	bit command len--
	JP	NZ, SKP01	; 10
	IN	A, (C)		; 12
	INC	BC		;  6
	LD	IXH, 8		; 11
SKP01:
	RLCA			;  4
	JP	C, WRITEDATA	; 10

	DEC	IXH		;  8	bit command len--
	JP	NZ, SKP02	; 10
	IN	A, (C)		; 12
	INC	BC		;  6
	LD	IXH, 8		; 11
SKP02:
	RLCA			;  4
	JP	C, COPYWORD	; 10

;------------------------------------------------------------------------------
COPYBYTE:
	; 00:コピー:次のビットパターン2bitが長さ、1バイトの距離情報
	LD	E, 0		;  7	E=長さをリセット

	;bitcmdを2bit読む
	DEC	IXH		;  8	bit command len--
	JP	NZ, SKP03	; 10
	IN	A, (C)		; 12
	INC	BC		;  6
	LD	IXH, 8		; 11
SKP03:
	RLCA			;  4
	RL	E		;  8

	DEC	IXH		;  8	bit command len--
	JP	NZ, SKP04	; 10
	IN	A, (C)		; 12
	INC	BC		;  6
	LD	IXH, 8		; 11
SKP04:
	RLCA			;  4
	RL	E		;  8	E=長さ

	EX	AF, AF'		;  4	bitcmd退避

	IN	A, (C)		; 12
	INC	BC		;  6

	PUSH	BC
	LD	C, E		;	

	PUSH	HL		; 11

	LD	E, A		;  4
	LD	D, $FF		;  7	HL=距離情報

	ADD	HL, DE

	POP	DE

COPYBYTE01:
	INC	C		;  4
COPYBYTE02:
	LD	B, 0
	INC	BC		;  4

COPYBYTE03:
	LDIR			; 21/16

	EX	DE, HL
	POP	BC
	EX	AF, AF'		;  4

	JP	(IY)	;DECODE01	; 10

;------------------------------------------------------------------------------
COPYWORD:
	; 01:コピー:2バイトの"距離+長さ"情報;長さが0の時はさらに1バイトの長さ情報
	;           上位13bit=距離情報 下位3bit=長さ情報
	EX	AF, AF'		;  4	bitcmd退避

	IN	A, (C)		; 12	AE=距離+長さ情報
	INC	BC		;  6
	IN	E, (C)		; 12
	INC	BC		;  6

	PUSH	BC
	LD	B, 0
	LD	C, E		;  4

	RRA			;  4	AE=距離+長さ情報を右シフト3回
	RR	E		;  8
	RRA			;  4
	RR	E		;  8
	RRA			;  4
	RR	E		;  8

	OR	$E0		;  7	上位3bitを立てる（マイナスの値になる）
	LD	D, A		;  4	HL=距離情報

	PUSH	HL		; 11	展開先を一時保存
	ADD	HL, DE
	POP	DE

	LD	A, C		;  4
	AND	7		;  7
	LD	C, A		;  4	E=長さ情報
	JP	NZ, COPYBYTE01	; 10	長さ0でなければ出力

	POP	BC
	IN	A, (C)		; 12	長さ0なら次バイトを取得
	INC	BC		;  6

	OR	A		;  4
	RET	Z		;	0なら抜ける

	PUSH	BC

	LD	C, A		;  4	C=長さ情報
	JP	COPYBYTE02	; 10

;------------------------------------------------------------------------------
GETCMD:
	RET			; 10

