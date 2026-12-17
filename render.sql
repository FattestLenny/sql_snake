set serveroutput on;
set feedback off;

HOST clear;

WHENEVER SQLERROR EXIT 1
BEGIN
	update_position();
	update_state();
	render_board();

END;
/

WHENEVER SQLERROR EXIT 1
DECLARE 
secs float := 1;
BEGIN

	select delaytime into secs from gamestate where rownum=1;

	DBMS_SESSION.SLEEP(secs);
END;
/
EXIT 0;
EOF
