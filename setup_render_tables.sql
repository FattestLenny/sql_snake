drop table if exists snake;
drop table if exists gamestate;
drop table if exists Food;

create table snake (
    id int ,
    x int,
    y int,
    symbol char,
    isHead boolean
);

-- Einstellungen
create table gamestate (
    delaytime float default 1,
    board_width int default 10 CHECK(board_width<=75),
    board_height int default 10 CHECK(board_height<=75),
    warp_around_edges boolean default false,
    score int default 0,
    static_speed bool default true
);

create table Food (
    x int,
    y int   
);

insert into snake values(1,5,5,'@',TRUE);
