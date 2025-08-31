################################################################################
# Ejercicio 2: Encontrar el número menor entre 3 y 5 números.
################################################################################

.data
    # --- Cadenas de texto para interactuar con el usuario ---
    prompt_cantidad: .asciiz "Cuantos numeros desea comparar (min 3, max 5): "
    prompt_numero:   .asciiz "Digite el numero "
    dos_puntos:      .asciiz ": "
    msg_resultado:   .asciiz "\nEl numero menor de los ingresados es: "
    msg_error:       .asciiz "Error: La cantidad debe ser un numero entre 3 y 5.\n"

.text
.globl main

main:
    # --------------------------------------------------------------------------
    # 1. Solicitar y leer la cantidad de números a comparar
    # --------------------------------------------------------------------------
    li $v0, 4                   # Carga el código para imprimir un string.
    la $a0, prompt_cantidad     # Carga la dirección del string a imprimir.
    syscall                     # Imprime el mensaje.

    li $v0, 5                   # Carga el código para leer un entero.
    syscall                     # El entero leído se guarda en $v0.
    move $t0, $v0               # Mueve la cantidad leída al registro $t0.

    # --------------------------------------------------------------------------
    # 2. Validar que la cantidad esté entre 3 y 5
    # --------------------------------------------------------------------------
    blt $t0, 3, error_cantidad  # Si $t0 < 3, salta a la sección de error.
    bgt $t0, 5, error_cantidad  # Si $t0 > 5, salta a la sección de error.

    # --------------------------------------------------------------------------
    # 3. Iniciar bucle para leer los números
    # --------------------------------------------------------------------------
    li $t1, 0                   # Inicializa un contador para el bucle ($t1 = 0).
    # El menor ($s0) se inicializará con el primer número leído.

loop_lectura:
    # --- Condición de salida del bucle ---
    beq $t1, $t0, fin_loop      # Si el contador ($t1) es igual a la cantidad ($t0), termina.

    # --- Imprimir mensaje para solicitar el siguiente número ---
    li $v0, 4
    la $a0, prompt_numero
    syscall

    li $v0, 1
    add $a0, $t1, 1             # Imprime el número de la iteración actual (contador + 1).
    syscall

    li $v0, 4
    la $a0, dos_puntos
    syscall

    # --- Leer el número ingresado por el usuario ---
    li $v0, 5                   # Código para leer un entero.
    syscall                     # El número se guarda en $v0.
    move $t2, $v0               # Mueve el número leído al registro temporal $t2.

    # --------------------------------------------------------------------------
    # 4. Lógica para encontrar el menor
    # --------------------------------------------------------------------------
    beq $t1, 0, es_el_primero   # Si es el primer número (contador == 0), se asume como el menor.

    # Compara el número actual ($t2) con el menor guardado ($s0).
    blt $t2, $s0, actualizar_menor  # Si $t2 < $s0, salta a 'actualizar_menor'.
    j continuar_loop                # Si no es menor, simplemente continúa.

es_el_primero:
    move $s0, $t2               # Asigna el primer número como el menor actual.
    j continuar_loop            # Salta al incremento del contador.

actualizar_menor:
    move $s0, $t2               # Actualiza el registro del menor ($s0) con el nuevo número.

continuar_loop:
    addi $t1, $t1, 1            # Incrementa el contador del bucle ($t1 = $t1 + 1).
    j loop_lectura              # Vuelve al inicio del bucle.

fin_loop:
    # --------------------------------------------------------------------------
    # 5. Mostrar el resultado final
    # --------------------------------------------------------------------------
    li $v0, 4                   # Código para imprimir string.
    la $a0, msg_resultado       # Carga el mensaje final.
    syscall

    li $v0, 1                   # Código para imprimir un entero.
    move $a0, $s0               # Mueve el número menor ($s0) a $a0 para imprimirlo.
    syscall

    j fin_programa              # Salta a la finalización del programa.

error_cantidad:
    # --- Manejo de error si la cantidad no es válida ---
    li $v0, 4                   # Código para imprimir string.
    la $a0, msg_error           # Carga el mensaje de error.
    syscall

fin_programa:
    # --- Termina la ejecución de forma limpia ---
    li $v0, 10                  # Carga el código para salir del programa.
    syscall