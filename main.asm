/*
* prelab1.asm
*
* Creado: 1/02/2026
* Autor : Diego Gabriel Montoya Wilhelm
* Descripción: Contador de 4 bits con dos botones 
*/
/****************************************/
// Encabezado (Definición de Registros, Variables y Constantes)
.include "M328PDEF.inc"      // Include definitions specific to ATMega328P
.org 0x0000
.def temp = r16
.def contador = r17
.def res2 = r18      
.def re1 = r19       
.def temp2 = r20
.def contador2 = r21
.def res1 = r22
.def carry = r14     ; Movido a r14 para evitar conflicto con r23
.def te1 = r24
.def re2 = r25
.def uno = r15       ; Movido a r15

    rjmp setup

setup:
    ; Configurar las salidas del primer contador D13-D10
    ldi temp, 0b00111111 ; D13,D12,D11,D10
	ldi temp2, 0b11111100 ; D5, D4, D3, D2
    out DDRB, temp
	out DDRD, temp2

    ; Configurar entradas de pushbuttons, A0(c1-), A1(c1+),
	ldi temp2, 0b00000000
    ldi temp, 0b00100000 ; A5 salida (Carry) y A2 salida
    out DDRC, temp
    ldi temp, 0b00011111 ;pullups A1, A0, A2, A3
    out PORTC, temp

    clr contador         ; Empezar en 00000000
	clr contador2
loop:
    
    ; contador
    mov temp, contador
    andi temp, 0x0F
    lsl temp ;00XXXX10
    lsl temp ;00XXX100
    in te1, PORTB
    andi te1, 0b00000011
    or temp, te1
    out PORTB, temp

    ; contador 2
    mov temp2, contador2
    andi temp2, 0x0F
	lsl temp2 
	lsl temp2
    in te1, PORTD
    andi te1, 0b11000011
    or temp2, te1
	out PORTD, temp2

sumac1:
    sbic PINC, 1    ; ver si esta presionado A1
    rjmp restac1    ; si llega a esta linea busca en el otro boton
    inc contador
    rcall antiR ;antirrebota al presionar
espera_sumac1:  ; Esperar a soltar
    sbis PINC, 1    ;verificar si esta presionado  
    rjmp espera_sumac1  ; si el boton sigue presionado mantener el bucle
	;cuando se suelta pasa linea
    rcall antiR ; Antirrebote al soltar
    rjmp loop;regresar al inicio

restac1:
    sbic PINC, 0    ; Verificar A0 si presiona, salta sino rjmp
    rjmp sumac2    ; Si llega a esta linea salta a ver el boton de suma

    dec contador ; restar al contador con corrimiento 2bits
    rcall antiR ;

espera_restac1: ;esperar a soltar
    sbis PINC, 0
    rjmp espera_restac1
    rcall antiR
    rjmp loop

	;---------contador2-----------
sumac2:
    sbic PINC, 4    ; ver si esta presionado A1
    rjmp restac2    ; si llega a esta linea busca en el otro boton
    inc contador2
    rcall antiR ;antirrebota al presionar
espera_sumac2:  ; Esperar a soltar
    sbis PINC, 4    ;verificar si esta presionado  
    rjmp espera_sumac2  ; si el boton sigue presionado mantener el bucle
	;cuando se suelta pasa linea
    rcall antiR ; Antirrebote al soltar
    rjmp loop;regresar al inicio

restac2:
    sbic PINC, 3    ; Verificar A0 si presiona, salta sino rjmp
    rjmp suma    ; Si llega a esta linea salta a ver el boton de suma

    dec contador2 ; restar al contador con corrimiento 2bits
    rcall antiR ;

espera_restac2: ;esperar a soltar
    sbis PINC, 3
    rjmp espera_restac2
    rcall antiR
    rjmp loop

suma:
    sbic PINC, 2    ; Verificar A0 si presiona, salta sino rjmp
    rjmp loop    ; Si llega a esta linea salta al inicio

    rcall antiR ;

espera_suma: ;esperar a soltar
    sbis PINC, 2
    rjmp espera_suma
    rcall antiR

    mov res1, contador
    andi res1, 0x0F ; evitar numeros en los primeros o ultimos 2 bits
    mov te1, contador2   
    andi te1, 0x0F
    mov res2, te1
    add res1, res2 ; suma

    ;PB1, PB0 (D9, D8)   
    mov te1, res1
    andi te1, 0b00001100 ; para mostrar solo los bits 2 y 3
    lsr te1;corrimiento a la derecha para que quede a la derecha jaja
    lsr te1
    in temp, PORTB
    andi temp, 0b11111100
    or te1, temp ;"suma" de lo que tenia antes el contador más lso ultimos dos del resultado
    out PORTB, te1

    ; PD7, PD6 (D7, D6)
    mov te1, res1
    andi te1, 0b00000011
    lsl te1 ;corrimiento a la izq. hasta los bits más significativos
    lsl te1
    lsl te1
    lsl te1
    lsl te1
    lsl te1
    in temp2, PORTD
    andi temp2, 0b00111111
    or te1, temp2
    out PORTD, te1

    cpi res1, 16
    brlo no_carry
    sbi PORTC, 5
    rjmp loop

no_carry:
    cbi PORTC, 5
    rjmp loop

; Antirrebote 
antiR:
	ldi r30, 255
    ldi r31, 255
delay1: 
    dec r30
	brne delay1
	dec r31
	brne delay1
	ret