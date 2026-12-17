set feedback off;
set verify off;
set serveroutput off;

whenever sqlerror exit 1
declare
last_key char;
begin

    select key into last_key from inputs where rownum=1;

    if('&1' = 'q' or last_key='q') then
        update inputs set key='&1';
        commit;
        RAISE_APPLICATION_ERROR(-20000, 'Verlassen');
    end if;

    if('&1' = 'w' or '&1' = 's' or '&1' = 'a' or '&1' = 'd') then
        update inputs set key='&1';
    end if;

end;
/

commit;



exit 0;
