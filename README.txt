Schamlose Zweckentfremdung von Bash und SQLPlus um Snake in PL/SQL spielen zu können.
Eigentliche Spiellogik rennt über PL/SQL Prozeduren, das wiederholte Spielfeld-Zeichnen,
und die Eingabelogik hab ich mit Bash-Blöcken umgesetzt, die man über die HOST Erweiterung 
von SQLPlus starten kann.

Ich hab das zuletzt nur mit einem normalen FreePDB1 Docker-Container auf Ubuntu getestet. 

zum aufrufen (2 WSL-Fenster) oder (2 normale Bash Terminals auf Linux) aufmachen.
in einem zuerst: sqlplus -s sys/oracle@localhost:1521/FREEPDB1 as sysdba @setup_score
dann: sqlplus -s sys/oracle@localhost:1521/FREEPDB1 as sysdba @setup_input
    -- In dem Fenster kann man dann mit W/A/S/D steuern.
dann im anderen: sqlplus -s sys/oracle@localhost:1521/FREEPDB1 as sysdba @start_game
    -- Da zeichnet er dann.

In meinem Fall war das Standardpasswort von Sys "oracle". 
Das muss man dann ggf. ändern: sys/PASSWORT@localhost.... (Beim eigentlichen Aufrufen der Setup-Sachen und in start_game.sql und setup_input.sql)

Am Schluss kann man auch noch seine Punktezahl eingeben wenn man möchte.
Die wird dann in einer kleinen Bestenliste angezeigt, die in einer eigenen Tabelle in FREEPDB gespeichert ist.

War keine sehr sinnvolle Verwendung meiner Zeit, hat aber Spaß gemacht.
Das soll nur ein Lösungsansatz sein wie man Echtzeitspiele in halb-reinem SQL schreiben kann.
Sowas gibts wahrscheinlich aber eh schon zigfach auf GitHub.
