*-----------------------------------------------------------
* Title      : PRAFIN23
* Date       : 19/05/2023
* Description: Emulador de la HAL9000
*-----------------------------------------------------------
    ORG $1000
EMEM:   DC.W $E082,$E09B,$E0B4,$E01D,$2020,$C006,$2031,$C017,$F160
        DC.W $F170,$CE70,$3040,$EFFD,$501E,$4008,$8000,$0001
        DC.W $0001,$0001,$0001,$0001,$0001,$0000,$0000,$0000
EIR:    DC.W 0 ;eregistro de instruccion
EPC:    DC.W 0 ;econtador de programa
ET0:    DC.W 0 ;eregistro T0
ET1:    DC.W 0 ;eregistro T1
EX2:    DC.W 0 ;eregistro X2
EX3:    DC.W 0 ;eregistro X3
EX4:    DC.W 0 ;eregistro X4
EX5:    DC.W 0 ;eregistro X5
EX6:    DC.W 0 ;eregistro X6
EX7:    DC.W 0 ;eregistro X7
ESR:    DC.W 0 ;eregistro de estado (00000000 00000CNZ)

START:
    CLR.W EPC

FETCH:
    ;--- IFETCH: INICIO FETCH
       ;*** En esta seccion debeis introducir el codigo necesario para cargar
       ;*** en el EIR la siguiente instruccion a ejecutar, indicada por el EPC,
	   ;*** y dejar listo el EPC para que apunte a la siguiente instruccion
	;EPC*2 para obtener el equivalente en la memoria del 68K
	MOVE.W #2,D5
	MULU.W EPC,D5 ;Para luego poder obtener dir. del 68K
	MOVE.W D5,A5
	;Obtenemos instrucci�n en EMEM, usando el EPC*2
	MOVE.W EMEM(A5),EIR 
	ADDQ.W #1,EPC         
    ;--- FFETCH: FIN FETCH
 
    ;--- IBRDECOD: INICIO SALTO A DECOD
        ;*** En esta seccion debeis preparar la pila para llamar a la subrutina
        ;*** DECOD, llamar a la subrutina, y vaciar la pila correctamente,
        ;*** almacenando el resultado de la decodificacion en D1
	MOVE.W #0,-(A7) ;reservar espacio pila para resultado
	MOVE.W EIR,-(A7) ;meter EIR en la pila
	JSR DECOD
	;MOVE.W (A7)+,EIR ;otra posible forma de 'descartar' EIR
	ADDQ.L #2,A7 ;descartamos en pila espacio correspondiente a EIR
	MOVE.W (A7)+,D1 ;Guardar el c�digo de eInstrucci�n en D1
    ;--- FBRDECOD: FIN SALTO A DECOD

    ;--- IBREXEC: INICIO SALTO A FASE DE EJECUCION
        ;*** Esta seccion se usa para saltar a la fase de ejecucion
        ;*** NO HACE FALTA MODIFICARLA
    ;Uso de D1 para saltar a la ejecuci�n
    MULU #6,D1
    MOVEA.L D1,A1
    JMP JMPLIST(A1)
JMPLIST:
    JMP ELOA
    JMP ESTO
    JMP ELOIP
    JMP ESTIP
    JMP EGOI
    JMP EGOZ
    JMP EGON
    JMP EEXIT
    JMP ECOPY
    JMP EADD
    JMP ESUB
    JMP EAND
    JMP ESET
    JMP EADQ
    JMP ELSH
    ;--- FBREXEC: FIN SALTO A FASE DE EJECUCION
    
    ;--- IEXEC: INICIO EJECUCION
        ;*** En esta seccion debeis implementar la ejecucion de cada einstr.
	; ESCRIBID EN CADA ETIQUETA LA FASE DE EJECUCION DE CADA INSTRUCCION
ELOA: ;LOA (ID=0)
    MOVE.W EIR,D4
	AND.W #%0000000000000001,D4 ;T0/T1?
	JSR EREG_GET ;Actualiza A4 (direcci�n de destino)
	MOVE.W EIR,D4
	AND.W #%0000000111111110,D4 ;Nos interesa direcci�n mmmmmmmm
	LSR #1,D4 
	MULU #2,D4 ;Para desplazarnos en el EMEM del 68K ==> mmmmmmmmm*2
	MOVE.W D4,A5
	MOVE.W EMEM(A5),(A4) ; Ti <== [M]
	
	;Update flags
	TST.W (A4)
	JSR CHANGE_ZN
	JMP FETCH
ESTO: ;STO (ID=1)
    MOVE.W EIR,D4
	AND.W #%0000000000000001,D4 ;T0/T1?
	JSR EREG_GET ;Actualiza A4 (direcci�n de destino)
	MOVE.W EIR,D4
	AND.W #%0000000111111110,D4
	LSR #1,D4
	MULU #2,D4
	MOVE.W D4,A5
	MOVE.W (A4),EMEM(A5) ; M <== [Ti]
	JMP FETCH
ELOIP: ;LOIP (ID=2)
    MOVE.W EIR,D4
	AND.W #%0000000000000001,D4 ;En D4 ==> num registro Ti
	JSR EREG_GET ;Actualiza A4 con dir en 68K de T0/T1 (seg�n)
	MOVE.L A4,A5 ;Direccion T0/T1 en A5
	JSR MOVE_BBB
	JSR EREG_GET ;en A4 ==> direccion 68K registro Xb
	MOVE.W A4,A6 ;copia dir para despu�s
	MOVE.W (A4),D4 ;Contenido de Xb en D4
	MULU.W #2,D4 ;Mult *2 (para movernos a trav�s de la mem del 68K)
	MOVE.W D4,A4
	MOVE.W EMEM(A4),(A5) ;En A5 guardamos el equivalente en EMEM
	ADD.W #1,(A6)
	
    ;UPDATE FLAGS
    TST.W (A5)
	JSR CHANGE_ZN
    JMP FETCH
ESTIP: ;STIP (ID=3)
    MOVE.W EIR,D4
	AND.W #%0000000000000001,D4 ;En D4 ==> num registro Ti
	JSR EREG_GET ;Actualiza A4 con dir en 68K de T0/T1 (seg�n)
	MOVE.L A4,A5 ;Direccion T0/T1 en A5
	JSR MOVE_BBB
	JSR EREG_GET ;en A4 ==> direccion 68K registro Xb
	MOVE.W A4,A6 ;copia dir para despu�s
	MOVE.W (A4),D4
	MULU.W #2,D4 ;Mult *2 (para movernos a trav�s de la mem del 68K)
	MOVE.W D4,A4
	MOVE.W (A5),EMEM(A4)
	ADD.W #1,(A6)
    JMP FETCH
EGOI: ;GOI (ID=4)
    MOVE.W EIR,D7
	AND.W #%0000000111111110,D7 ; Interesa direcci�n M
	LSR #1,D7
	MOVE.W D7,EPC ;Salto incondicional, cambio EPC
	JMP FETCH
EGOZ: ;GOZ (ID=5)
    MOVE.W EIR,D7
	AND.W #%0000000111111110,D7
	LSR #1,D7
	MOVE.W ESR,D6
	BTST.L #0,D6
	BEQ GOZ_END ;Si el SR es 0, entonces no es cero
	MOVE.W D7,EPC
	GOZ_END:
	JMP FETCH
EGON: ;GON (ID=6)
    MOVE.W EIR,D7
	AND.W #%0000000111111110,D7
	LSR #1,D7
	MOVE.W ESR,D6
	BTST.L #1,D6
	BEQ GON_END
	MOVE.W D7,EPC
	GON_END:
	JMP FETCH
EEXIT: ;EXIT (ID=7)
    SIMHALT 
ECOPY: ;COPY (ID=8)
	JSR MOVE_BBB
	JSR EREG_GET 
	MOVE.L A4,A5 ;reg Rb en A5
	JSR MOVE_CCC
	JSR EREG_GET ;reg Rc en A4
	MOVE.W (A5),(A4)
	
	;cambiar flags Z y N seg�n Rc (destino)
	TST.W (A4)
	JSR CHANGE_ZN
	JMP FETCH
EADD: ;ADD (ID=9)
	JSR MOVE_AAA
	JSR EREG_GET
	MOVE.L A4,A6 ;Ra en A6
	JSR MOVE_BBB
	JSR EREG_GET
	MOVE.L A4,A5 ;Rb en A5
	JSR MOVE_CCC
	JSR EREG_GET ;Rc en A4
	MOVE.W (A6),D6
	MOVE.W (A5),D5
	ADD.W D6,D5 ;[Rb]+[Ra]
	JSR CHANGE_CZN ;UPDATE FLAGS
	MOVE.W D5,(A4) ;Resultado ADD se mueve a Rc
	JMP FETCH
ESUB: ;SUB (ID=10)
    JSR MOVE_AAA
	JSR EREG_GET
	MOVE.L A4,A6 ;Ra en A6
	JSR MOVE_BBB
	JSR EREG_GET
	MOVE.L A4,A5 ;Rb en A5
	JSR MOVE_CCC
	JSR EREG_GET ;Rc en A4
	MOVE.W (A6),D6 ;Ra en D6
	MOVE.W (A5),D5 ;Rb en D5
	
	; Resta en formato A+(!B+1)
	NOT.W D6 
	ADD.W #1,D6
	ADD.W D6,D5
	
	JSR CHANGE_CZN ;UPDATE FLAGS
	MOVE.W D5,(A4) ;Resultado SUB se mueve a Rc
	JMP FETCH
EAND: ;AND (ID=11)
	JSR MOVE_AAA
	JSR EREG_GET
	MOVE.L A4,A6 ;Ra en A6
	JSR MOVE_BBB
	JSR EREG_GET
	MOVE.L A4,A5 ;Rb en A5
	JSR MOVE_CCC
	JSR EREG_GET ;Rc en A4
	MOVE.W (A6),D6
	MOVE.W (A5),D5
	AND.W D6,D5
	MOVE.W D5,(A4) ;Resultado AND en Rc
	
	;UPDATE FLAGS
	TST.W (A4)
	JSR CHANGE_ZN
	JMP FETCH
ESET: ;SET (ID=11)
    JSR MOVE_CCC
	JSR EREG_GET ;Rc en A4
	MOVE.W EIR,D0
	AND.W #%0000011111111000,D0 ; Interesa const kkkkkkkk
	LSR #3,D0
	EXT.W D0 ;Extensi�n de signo
	MOVE.W D0,(A4)
	
	;UPDATE FLAGS
	TST.W (A4)
	JSR CHANGE_ZN
	JMP FETCH
EADQ: ;ADQ (ID=12)
	JSR MOVE_CCC
	JSR EREG_GET ;Rc en A4
	MOVE.W EIR,D0
	AND.W #%0000011111111000,D0 ; kkkkkkkk
	LSR #3,D0
	EXT.W D0
	MOVE.W (A4),D4
	ADD.W D0,D4
    JSR CHANGE_CZN ;UPDATE FLAGS
	MOVE.W D4,(A4)
	JMP FETCH
ELSH: ;LSH (ID=13)
    MOVE.W EIR,D4
    AND.W #%0000000000000001,D4 
    MOVE.W D4,D3 ;En D3 ==> n (!Left/Right)
    JSR MOVE_BBB
    JSR EREG_GET 
    MOVE A4,A5 ;en A5 ==> direccion 68K registro Xb
    MOVE.W (A5),D5
    JSR MOVE_AAA ;en D4, ppp (const 1-8)
    TST.W D3
    BEQ SHIFTLEFT
    SHIFTRIGHT:
    LSR D4,D5
    JSR CHANGE_CZN ;UPDATE FLAGS
    MOVE.W D5,(A5)
    JMP FETCH
    SHIFTLEFT:
    LSL D4,D5
    JSR CHANGE_CZN ;UPDATE FLAGS
    MOVE.W D5,(A5)
    JMP FETCH
    ;--- FEXEC: FIN EJECUCION
    
    ;--- ISUBR: INICIO SUBRUTINAS
        ;*** Aqui debeis incluir las subrutinas que necesite vuestra solucion
        ;*** SALVO DECOD, que va en la siguiente seccion
    
    ;Subrutinas DE USUARIO
	MOVE_AAA: ;mueve 'aaa'. Guarda en D4
	MOVE.W EIR,D0
	AND.W #%0000011100000000,D0
	LSR #8,D0
	MOVE.W D0,D4
	CLR.W D0
	RTS
	
	MOVE_BBB: ;mueve 'bbb'. Guarda en D4
	MOVE.W EIR,D0
	AND.W #%0000000001110000,D0
	LSR #4,D0
	MOVE.W D0,D4
	CLR.W D0
	RTS
	
	MOVE_CCC: ;mueve 'ccc'. Guarda en D4
	MOVE.W EIR,D0
	AND.W #%0000000000000111,D0
	MOVE.W D0,D4
	CLR.W D0
	RTS

	EREG_GET: 
    ;no podemos afirmar rotundamente que los registros T0,T1,X2,...X7
    ;vayan a estar siempre en el mismo orden, por ello esta subrutina
    
	;subrutina de usuario usando par�metro D4
	;Al final carga direcci�n de registro en A4
	CMP.W #0,D4
	BEQ CA0
	CMP.W #1,D4
	BEQ CA1
	CMP.W #2,D4
	BEQ CA2
	CMP.W #3,D4
	BEQ CA3
	CMP.W #4,D4
	BEQ CA4
	CMP.W #5,D4
	BEQ CA5
	CMP.W #6,D4
	BEQ CA6
	CMP.W #7,D4
	CA7:
	LEA EX7,A4
	RTS
	CA6:
	LEA EX6,A4
	RTS
	CA5:
	LEA EX5,A4
	RTS
	CA4:
	LEA EX4,A4
	RTS
	CA3:
	LEA EX3,A4
	RTS
	CA2:
	LEA EX2,A4
	RTS
	CA1:
	LEA ET1,A4
	RTS
	CA0:
	LEA ET0,A4
	RTS
        
    CHANGE_ZN: 
    ;cambiar ZN del SR emulado por el valor de los ZN en el SR del 68K
    ;OJO: tras haber hecho TST
	MOVE.W SR,D7
	BTST.L #2,D7
	BNE ISZERO ;BNE porque si Z=1 es porque is "not equal to 0"
	NOTZERO:
	AND.W #%0000000000000110,ESR
	BTST.L #3,D7
	BNE ISNEGATIVE
	BRA NOTNEGATIVE
	ISZERO:
	OR.W #%0000000000000001,ESR
	BTST.L #3,D7
	BNE ISNEGATIVE
	
	NOTNEGATIVE:
	AND.W #%0000000000000101,ESR
	RTS
	ISNEGATIVE:
	OR.W #%0000000000000010,ESR
	RTS
	
	CHANGE_CZN: ;Cambia todos los ESR (C,Z,N)
	;Sustituye directamente por los SR del 68K. Usar immediatamente
	;OJO: tras haber realizado la operaci�n que cambia los flags
	MOVE.W SR,D7
	BTST.L #2,D7
	BNE CZN_ISZERO ;BNE porque si Z=1 es porque is "not equal to 0"
	CZN_NOTZERO:
	AND.W #%0000000000000110,ESR
	BTST.L #3,D7
	BNE CZN_ISNEGATIVE
	BRA CZN_NOTNEGATIVE
	CZN_ISZERO:
	OR.W #%0000000000000001,ESR
	BTST.L #3,D7
	BNE CZN_ISNEGATIVE
	
	CZN_NOTNEGATIVE:
	AND.W #%0000000000000101,ESR
	BTST.L #0,D7
	BNE CZN_ISCARRY
	BRA CZN_NOTCARRY
	CZN_ISNEGATIVE:
	OR.W #%0000000000000010,ESR
	BTST.L #0,D7
	BNE CZN_ISCARRY
	
	CZN_NOTCARRY:
	AND.W #%0000000000000011,ESR
	RTS
	CZN_ISCARRY:
	OR.W #%0000000000000100,ESR
	RTS
    ;--- FSUBR: FIN SUBRUTINAS
    
    ;--- IDECOD: INICIO DECOD
        ;*** Tras la etiqueta DECOD, debeis implementar la subrutina de 
        ;*** decodificacion, que debera ser de libreria, siguiendo la interfaz
        ;*** especificada en el enunciado
DECOD: 
	MOVE.L D0,-(A7) ;guardamos valor original de D0 arriba de la pila
	MOVE.W 8(A7),D0 ; deberia ser el valor de EIR (instruccion)
	;D0 traido de FETCH, contiene (A0), es decir (EMEM)
	BTST.L #15,D0 ;BIT 15 = M�S SIGNIFICATIVO
	BNE BLOQUE1 ;branch if Z=0 , osea, NOT ZERO, osea 1
	
	BLOQUE0: ;1er bit = 0
	BTST.L #14,D0
	BEQ BLOQUE00 ;branch if bit is 0
		BLOQUE01: ;01
		BTST.L #13,D0
		BNE BLOQUE011
			BLOQUE010: ;010
			BTST.L #12,D0
			BNE BLOQUE0101
				BLOQUE0100: ;GOI (ID=4)
				;10(A7) es la posicion de la pila donde deberia encontrarse
                ; el espacio reservado para escribir el resultado
				MOVE.W #4,10(A7) 
				BRA DEC_END
				BLOQUE0101: ;GOZ (ID=5)
				MOVE.W #5,10(A7)
				BRA DEC_END
			BLOQUE011: ; GON (ID=6)
			MOVE.W #6,10(A7)
			BRA DEC_END
		BLOQUE00: ;00
		BTST.L #13,D0
		BNE BLOQUE001
			BLOQUE000:
			BTST.L #12,D0
			BNE BLOQUE0001
				BLOQUE0000: ;LOA(ID=0)
				MOVE.W #0,10(A7)
				BRA DEC_END
				BLOQUE0001: ;STO(ID=1)
				MOVE.W #1,10(A7)
				BRA DEC_END
			BLOQUE001:
			BTST.L #12,D0
			BNE BLOQUE0011	
				BLOQUE0010: ;LOIP(ID=2)
				MOVE.W #2,10(A7)
				BRA DEC_END
				BLOQUE0011: ;STIP(ID=3)
				MOVE.W #3,10(A7)
				BRA DEC_END
		
	BLOQUE1: ;1er bit = 1
	BTST.L #14,D0
	BNE BLOQUE11
		BLOQUE10: ;EXIT (ID=7)
		MOVE.W #7,10(A7)
		BRA DEC_END
		BLOQUE11: ;11
		BTST.L #13,D0
		BNE BLOQUE111
			BLOQUE110:
			BTST.L #12,D0
			BNE BLOQUE1101
				BLOQUE1100:
				BTST.L #11,D0
				BNE BLOQUE11001
					BLOQUE11000: ;COPY (ID=8)
					MOVE.W #8,10(A7)
					BRA DEC_END
					BLOQUE11001: ;ADD (ID=9)
					MOVE.W #9,10(A7)
					BRA DEC_END
				BLOQUE1101:
				BTST.L #11,D0
				BNE BLOQUE11011
					BLOQUE11010: ;SUB (ID=10)
					MOVE.W #10,10(A7)
					BRA DEC_END
					BLOQUE11011: ;AND (ID=11)
					MOVE.W #11,10(A7)
					BRA DEC_END
			BLOQUE111:
			BTST.L #12,D0
			BNE BLOQUE1111
				BLOQUE1110:
				BTST.L #11,D0
				BNE BLOQUE11101
					BLOQUE11100: ;SET (ID=12)
					MOVE.W #12,10(A7)
					BRA DEC_END
					BLOQUE11101: ;ADQ (ID=13)
					MOVE.W #13,10(A7)
					BRA DEC_END
				BLOQUE1111: ;LSH(ID=14)
				MOVE.W #14,10(A7)
				BRA DEC_END
	
	DEC_END: ; restaurar valor D0 y volver de subrutina
	MOVE.L (A7)+,D0
	RTS
    ;--- FDECOD: FIN DECOD
    END    START


*~Font name~Courier New~
*~Font size~10~
*~Tab type~1~
*~Tab size~4~
