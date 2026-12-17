zum aufrufen 2 WSL-Fenster aufmachen.
in einem zuerst: sqlplus -s sys/oracle@localhost:1521/FREEPDB1 as sysdba @setup_score
dann: sqlplus -s sys/oracle@localhost:1521/FREEPDB1 as sysdba @setup_input
dann im anderen: sqlplus -s sys/oracle@localhost:1521/FREEPDB1 as sysdba @start_game