
set serveroutput on;
set feedback off;

drop table inputs;

commit;

create table inputs(
	key char,
	direction char
);

insert into inputs values('P',' ');

commit;


begin
	dbms_output.put_line('druecken Sie q um zu verlassen');
end;
/

HOST echo .; while [ $? -eq 0 ]; do read -srn1 input; sqlplus -s sys/oracle@localhost:1521/FREEPDB1 as sysdba @input $input; done

EXIT;
