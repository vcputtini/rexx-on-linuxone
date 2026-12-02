#!/usr/bin/env regina
/* ==============================================================================
 * ------------------------------------------------------------------------------
 * File:           s390x_ls_video.rexx
 * Subject:        Ler a saida dos comandos ls* nativos do
 *                 s390x (RHEL9+/s390-tools)
 * Description:    Le as saidas e reproduz em "video"
 * ------------------------------------------------------------------------------
 * Author:         Volnei Cervi Puttini
 * Contact:        vcputtini@vcplinux.com.br
 * Created:        2026-12-01
 * Last Modified:  2026-12-01
 * Version         1.0.1
 * Licence:        MIT / Proprietário
 * ------------------------------------------------------------------------------
 * Usage:          ./s390x_ls_video.rexx [intervalo_seg] [modo: auto|pause]
 * Example:        ./s390x_ls_video.rexx 3 auto
 *                 ./s390x_ls_video.rexx 0 pause
 * Dependencies:   regina-rexx 3.9+ s390x
 * ------------------------------------------------------------------------------
 * ==============================================================================
 */

PARSE ARG delay_sec mode .
IF delay_sec = '' THEN delay_sec = 3
IF mode = ''      THEN mode = 'auto'
mode = TRANSLATE(STRIP(mode))

/* Lista de comandos ls* nativos do s390x (s390-tools) no RHEL 9+ */
cmds.0 = 6
cmds.1 = 'lszdev --configured --online'
cmds.2 = 'lsdasd -l'
cmds.3 = 'lsqeth -p'
cmds.4 = 'lszfcp -V'
cmds.5 = 'lszcrypt -V'
cmds.6 = 'lsreipl'

/* Stems globais de saida/erro compartilhadas entre RunCmd e RenderFrame */
out. = ''
out.0 = 0
err. = ''
err.0 = 0

/* Altura util do terminal (fallback 18 linhas uteis) */
CALL RunCmd 'tput lines 2>/dev/null'
IF rc = 0 & out.0 > 0 & DATATYPE(STRIP(out.1), 'W') THEN DO
  term_h = STRIP(out.1) + 0
  IF term_h > 8 THEN
    max_rows = term_h - 6
  ELSE
    max_rows = 18
END
ELSE
  max_rows = 18

/* Verifica se o binario existe e executa cada comando */
DO i = 1 TO cmds.0
  full_cmd = cmds.i
  bin_name = WORD(full_cmd, 1)

  CALL RunCmd 'command -v ' || bin_name || ' >/dev/null 2>&1'
  IF rc \= 0 THEN DO
    CALL ClearStem 'out.'
    CALL ClearStem 'err.'
    msg = 'Binario "' || bin_name || '" nao encontrado (verifique o pacote s390-tools).'
    CALL RenderFrame bin_name, full_cmd, 127, max_rows, msg
    CALL WaitStep delay_sec, mode
    ITERATE
  END

  CALL RunCmd full_cmd
  CALL RenderFrame bin_name, full_cmd, rc, max_rows, ''
  CALL WaitStep delay_sec, mode
END

/* Rodape final indicando encerramento do "video" */
ADDRESS SYSTEM 'tput clear'
SAY 'Reproducao concluida (' || cmds.0 || ' comandos s390x processados).'
EXIT 0

/* ----------------------------------------------------------------------------
 * Limpa uma stem (out. ou err.) de forma segura
 * ---------------------------------------------------------------------------- */
ClearStem: PROCEDURE EXPOSE out. err.
  PARSE ARG stem_target
  stem_target = TRANSLATE(STRIP(stem_target))
  IF stem_target = 'OUT.' THEN DO
    DROP out.
    out. = ''
    out.0 = 0
  END
  ELSE IF stem_target = 'ERR.' THEN DO
    DROP err.
    err. = ''
    err.0 = 0
  END
  RETURN

/* ----------------------------------------------------------------------------
 * Executa comando no shell via ADDRESS SYSTEM capturando stdout, stderr e RC
 * ---------------------------------------------------------------------------- */
RunCmd: PROCEDURE EXPOSE rc out. err.
  PARSE ARG cmd_str

  CALL ClearStem 'out.'
  CALL ClearStem 'err.'

  ADDRESS SYSTEM cmd_str ,
    WITH OUTPUT STEM out. ,
         ERROR  STEM err.

  IF \DATATYPE(out.0, 'W') THEN out.0 = 0
  IF \DATATYPE(err.0, 'W') THEN err.0 = 0
  RETURN rc

/* ----------------------------------------------------------------------------
 * Renderiza um "quadro" limpo no terminal com cabecalho, dados e erros
 * ---------------------------------------------------------------------------- */
RenderFrame: PROCEDURE EXPOSE out. err.
  PARSE ARG title, cmd_str, cmd_rc, rows_limit, fixed_msg

  IF \DATATYPE(rows_limit, 'W') | rows_limit < 1 THEN rows_limit = 18
  IF \DATATYPE(out.0, 'W')      THEN out.0 = 0
  IF \DATATYPE(err.0, 'W')      THEN err.0 = 0

  ADDRESS SYSTEM 'tput clear'

  ts = DATE('S') || ' ' || TIME()
  SAY '========================================================================'
  SAY ' [S390X VIDEO] ' || title || '   |   ' || ts || '   |   RC=' || cmd_rc
  SAY ' CMD: ' || cmd_str
  SAY '========================================================================'

  IF fixed_msg \= '' THEN DO
    SAY ' [AVISO] ' || fixed_msg
    RETURN
  END

  /* Imprime linhas de STDOUT respeitando a altura do terminal */
  IF out.0 = 0 THEN DO
    SAY ' (sem saida padrao / nenhum dispositivo retornado)'
  END
  ELSE DO j = 1 TO out.0
    IF j > rows_limit THEN DO
      omitted = out.0 - rows_limit
      SAY ' ... (' || omitted || ' linha(s) omitida(s) para caber no quadro) ...'
      LEAVE
    END
    SAY out.j
  END

  /* Imprime linhas de STDERR se houver */
  IF err.0 > 0 THEN DO
    SAY '--- STDERR ---'
    DO k = 1 TO err.0
      SAY ' [ERR] ' || err.k
    END
  END
  RETURN

/* ----------------------------------------------------------------------------
 * Pausa entre quadros: modo automatico (sleep) ou manual (ENTER)
 * ---------------------------------------------------------------------------- */
WaitStep: PROCEDURE
  PARSE ARG secs, run_mode
  IF run_mode = 'PAUSE' THEN DO
    SAY ''
    SAY 'Pressione ENTER para o proximo quadro...'
    PULL .
  END
  ELSE DO
    IF DATATYPE(secs, 'N') & secs > 0 THEN
      ADDRESS SYSTEM 'sleep ' || secs
  END
  RETURN

