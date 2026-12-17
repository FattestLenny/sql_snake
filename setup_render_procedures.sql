create or replace procedure render_board as
foodinstance food%ROWTYPE;
-- Hier in VARRAY() Width einsetzen
TYPE array_of_chars IS VARRAY(75) OF CHAR;
-- Hier in VARRAY() Height einsetzen
TYPE array_of_array IS VARRAY(75) OF array_of_chars;
board array_of_array := array_of_array();
CURSOR snake_cursor IS SELECT * FROM snake;
gamestate_instance gamestate%ROWTYPE;
begin

    select * into gamestate_instance from gamestate where rownum=1;

    for y in 1 .. gamestate_instance.board_height loop
        board.Extend;
        board(y) := array_of_chars();
        for x in 1 .. gamestate_instance.board_width loop
            board(y).Extend;
            board(y) (x) := ' ';
        end loop;
    end loop;

    for snake_part in snake_cursor loop
        board(snake_part.y) (snake_part.x) := snake_part.symbol;
    end loop;

    select * into foodinstance from food where rownum=1;

    board(foodinstance.y) (foodinstance.x) := 'A'; 

    dbms_output.put_line('Punkte: ' || gamestate_instance.score);
    for i in 0 .. gamestate_instance.board_width + 1 loop
        dbms_output.put('#');
    end loop;
    dbms_output.put_line('');

    for y in 1 .. gamestate_instance.board_height loop
        dbms_output.put('#');
        for x in 1 .. gamestate_instance.board_width loop
            dbms_output.put(board(y) (x));
        end loop;
        dbms_output.put_line('#');
    end loop;
    
    for i in 0 .. gamestate_instance.board_width + 1 loop
        dbms_output.put('#');
    end loop;
    dbms_output.put_line('');

end;
/

create or replace procedure update_position as
input_instance inputs%ROWTYPE;
cursor snake_cursor is select * from snake order by id asc;
last_snakepart snake%ROWTYPE;
begin

    for snakepart in snake_cursor loop
        if snakepart.id = 1 then
            last_snakepart := snakepart;
            continue;
        end if;
        update snake set x=last_snakepart.x, y=last_snakepart.y where id=snakepart.id;
        last_snakepart := snakepart;
    end loop;

    select * into input_instance from inputs where rownum=1;

    if input_instance.key = 'w' and input_instance.direction!='s' and input_instance.direction!='w' then
        update inputs set direction='w';
        input_instance.direction:='w';
    elsif input_instance.key = 'a' and input_instance.direction!='d' and input_instance.direction!='a' then
        update inputs set direction='a';
        input_instance.direction:='a';
    elsif input_instance.key = 's' and input_instance.direction!='w' and input_instance.direction!='s' then
        update inputs set direction='s';
        input_instance.direction:='s';
    elsif input_instance.key = 'd' and input_instance.direction!='a' and input_instance.direction!='d' then
        update inputs set direction='d';
        input_instance.direction:='d';
    end if;

    case input_instance.direction
        when 'w' then update snake set y = y-1 where isHead=true;
        when 's' then update snake set y = y+1 where isHead=true;
        when 'a' then update snake set x = x-1 where isHead=true;
        when 'd' then update snake set x = x+1 where isHead=true;
        else NULL;
    end case;
    commit;
end;
/

create or replace procedure update_state as
head_instance snake%ROWTYPE;
tail_instance snake%ROWTYPE;
food_instance food%ROWTYPE;
maxid int := 0;
last_key char;
poscount int := 0;

gamestate_instance gamestate%ROWTYPE;
begin

    select key into last_key from inputs where rownum=1;
    if(last_key = 'q') then
        commit;
        RAISE_APPLICATION_ERROR(-20000, 'Verlassen');
    end if;

    select * into gamestate_instance from gamestate where rownum=1;

    select * into head_instance from snake where IsHead=1 and rownum=1;

    if gamestate_instance.warp_around_edges = false then
        if (head_instance.x<1 OR head_instance.x>gamestate_instance.board_width) OR (head_instance.y<1 OR head_instance.y>gamestate_instance.board_height) then
            RAISE_APPLICATION_ERROR(-20000, 'Hindernis');
        end if;
    else 
        if (head_instance.x<1) then
            update snake set x=gamestate_instance.board_width where isHead=true;
        elsif(head_instance.x>gamestate_instance.board_width) then
            update snake set x=1 where isHead=true;
        end if;

        if (head_instance.y<1) then
            update snake set y=gamestate_instance.board_height where isHead=true;
        elsif(head_instance.y>gamestate_instance.board_height) then
            update snake set y=1 where isHead=true;
        end if;
    end if;

    select count(*) into poscount from snake where x=head_instance.x and y=head_instance.y and isHead=false;
    if(poscount>0) then
        RAISE_APPLICATION_ERROR(-20000, 'Selbstmord');
    end if;

    select * into food_instance from food where rownum=1;
    if food_instance.x = head_instance.x and food_instance.y = head_instance.y
    then
        delete food;

        set_food;
        
        select max(id) into maxid from snake;
        select * into tail_instance from snake where id=maxid;

        insert into snake (id, x, y, symbol, isHead) 
            values(maxid+1,tail_instance.x,tail_instance.y,'O',false);

        update gamestate set score = score + 1;
        if gamestate_instance.static_speed=false and gamestate_instance.delaytime>0.5 then
            update gamestate set delaytime=gamestate_instance.delaytime-0.04;
        end if;
    end if;
    
end;
/

create or replace procedure set_food as
food_x int := 1;
food_y int := 1;
width int := 0;
height int := 0;
cnt int := 1;
begin
    select board_width into width from gamestate where rownum=1;
    select board_height into height from gamestate where rownum=1;
    
    loop
        food_x := trunc(dbms_random.value(1, width + 1));
        food_y := trunc(dbms_random.value(1, height + 1));

        select count(*)
        into cnt
        from snake
        where x = food_x
          and y = food_y;

        exit when cnt = 0; 
    end loop;

    insert into food (x, y) values (food_x, food_y);
end;
/
