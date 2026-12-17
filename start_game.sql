@setup_render_tables
@setup_render_procedures

insert into gamestate values(0.2,15,15,true,0,false);
update inputs set key=' ',direction=' ';
commit;

exec set_food;
commit;

HOST echo .; while [ $? -eq 0 ]; do sqlplus -s sys/oracle@localhost:1521/FREEPDB1 as sysdba @render; done

whenever sqlerror exit 0
declare
hasquit char;
begin
    select key into hasquit from inputs where rownum=1;
    if hasquit='q' then
        RAISE_APPLICATION_ERROR(-20000, 'Verlassen');
    end if;
end;
/

HOST read -t 1 -n 10000 discard

accept username char prompt 'Gib deinen Namen ein(Max. 20 Zeichen):';

set serveroutput on;
set feedback off;
set verify off;

declare 
scorevar int := 0;
begin
    select score into scorevar from gamestate where rownum=1;
    insert into score values('&username',scorevar,'<----- DU');
    dbms_output.put_line('############## TOP-10 SCORES ##############');
    commit;
end;
/

select full_name, score, p
from score where rownum<=10 order by score desc;

update score set p='';
update inputs set key=' ',direction=' ';
commit;

EXIT;
