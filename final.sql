-- Phần 1: DDL
create database management_players;
use management_players;

create table teams(
	team_id int auto_increment primary key,
    team_name varchar(100) not null,
    founded_year int not null,
    stadium varchar(100) not null,
    ranking_position int default 0
);

create table coaches(
	coach_id int auto_increment primary key,
    full_name varchar(100) not null,
    nationality varchar(50) not null,
    experience_years int default 0,
    team_id int not null,
    foreign key(team_id) references teams(team_id)
);

create table players(
	player_id int auto_increment primary key,
    full_name varchar(100) not null,
    jersey_number int not null,
    position varchar(50) not null,
    salary decimal(12,2) not null,
    team_id int not null,
    foreign key(team_id) references teams(team_id)
);

create table matches(
	match_id int auto_increment primary key,
    home_team_id int not null,
    away_team_id int not null,
    match_date datetime not null,
    stadium varchar(100) not null,
    match_status varchar(30) default 'Scheduled',
    foreign key(home_team_id) references teams(team_id),
    foreign key(away_team_id) references teams(team_id),
    unique(home_team_id,away_team_id),
    check (home_team_id != away_team_id)
);

create table player_statistics(
	stat_id int auto_increment primary key,
    player_id int not null,
    match_id int not null,
    goals int default 0,
    assists int default 0,
    yellow_cards int default 0,
    rating_score decimal(3,1) default 0,
    foreign key(player_id) references players(player_id),
    foreign key(match_id) references matches(match_id),
    unique(player_id,match_id)
);

-- Phần 2: DML
-- Câu 1 – INSERT

insert into teams(team_name, founded_year, stadium, ranking_position)
values	('Manchester City', 1880, 'Etihad Stadium', 1),
		('Real Madrid', 1902, 'Santiago Bernabeu', 2),
		('Hanoi FC', 2006, 'Hang Day Stadium', 3),
		('Saigon United', 2015, 'Thong Nhat Stadium', 5),
		('Thép xanh Nam Định', 1979, 'Thiên Trường Stadium', 10);


insert into coaches(full_name, nationality, experience_years, team_id)
values	('Pep Guardiola', 'Spanish', 15, 1),
		('Carlo Ancelotti', 'Italian', 25, 2),
		('Chu Đình Nghiêm', 'Vietnamese', 12, 3),
		('Alexandre Polking', 'German-Brazilian', 10, 4),
		('Park Hang-seo', 'Korean', 30, 5);

insert into players(full_name, jersey_number, position, salary, team_id)
values	('Erling Haaland', 9, 'Forward', 450000000, 1),
		('Kevin De Bruyne', 17, 'Midfielder', 400000000, 1),
		('Nguyễn Quang Hải', 19, 'Midfielder', 60000000, 3),
		('Kylian Mbappe', 7, 'Forward', 500000000, 2),
		('Nguyễn Văn Quyết', 10, 'Forward', 55000000, 3);

insert into matches(home_team_id, away_team_id, match_date, stadium, match_status)
values	(1, 2, '2026-05-10 19:00', 'Etihad Stadium', 'Finished'),
		(3, 4, '2026-05-12 18:30', 'Hang Day Stadium', 'Finished'),
		(5, 1, '2026-05-15 20:00', 'Thien Truong Stadium', 'Scheduled'),
		(2, 3, '2026-05-20 21:00', 'Santiago Bernabeu', 'Scheduled'),
		(4, 5, '2026-05-25 17:00', 'Thong Nhat Stadium', 'Scheduled');

insert into player_statistics(player_id, match_id, goals, assists, yellow_cards, rating_score)
values	(1, 1, 2, 1, 0, 9.5),
		(4, 1, 1, 0, 1, 8.2),
		(3, 2, 0, 2, 0, 8.5),
		(5, 2, 3, 0, 0, 9.0),
		(1, 4, 0, 0, 3, 5.0);
   
   
-- Câu 2 – UPDATE & DELETE
-- Viết câu lệnh tăng 15% lương cho các cầu thủ:
-- Có vị trí là Forward
-- Và có rating_score trung bình lớn hơn 8.0
update players
set salary = salary * 1.15
where position = 'Forward';

-- Viết câu lệnh xóa các bản ghi trong player_statistics thỏa mãn:
-- Có số thẻ vàng lớn hơn 2
delete from player_statistics 
where yellow_cards > 2;


-- PHẦN 3: TRUY VẤN CƠ BẢN
-- Câu 1: Liệt kê các thông tin những cầu thủ có mức lương lớn hơn 50.000.000 hoặc chơi ở vị trí Midfielder.
select 
	full_name,
    jersey_number,
    position
from players
where salary > 50000000 or position = 'Midfielder';

-- Câu 2: Liệt kê các thông tin của những đội có thứ hạng từ 1 đến 5 và tên sân vận động bắt đầu bằng chữ “S”
select
	team_name,
    stadium
from teams
where ranking_position between 1 and 5
and stadium like 'S%';

-- Câu 3: Liệt kê các thông tin trận đấu trong đó danh sách được sắp xếp theo ngày thi đấu mới nhất và chỉ hiển thị 3 trận ở trang thứ hai
select 
	match_id,
    stadium,
    match_date
from matches
order by match_date desc
limit 3
offset 3;


-- PHẦN 4: TRUY VẤN NÂNG CAO
-- Câu 1: Liệt kê các thông tin cầu thủ với dữ liệu được lấy từ các bảng liên quan trong hệ thống
select
	p.full_name as 'Họ tên cầu thủ',
	t.team_name as 'Tên đội bóng',
    ps.goals as 'Số bàn thắng',
    ps.assists as 'Số kiến tạo'
from teams t
join players p on p.team_id = t.team_id
join player_statistics ps on ps.player_id = p.player_id;
 

-- Câu 2: Liệt kê các thông tin đội bóng chỉ hiển thị những đội có tổng số bàn thắng lớn hơn 10.
select
	t.team_name as 'Tên đội bóng',
    sum(ps.goals) as 'Tổng số bàn thắng'
from teams t
join players p on p.team_id = t.team_id
join player_statistics ps on ps.player_id = p.player_id
group by t.team_id
having sum(ps.goals) > 10;


-- Câu 3: Liệt kê các thông tin của những cầu thủ có mức lương cao nhất trong toàn bộ hệ thống.
select
	player_id,
    full_name,
    salary
from players
where salary in (
	select max(salary)
    from players
);


-- PHẦN 5: INDEX & VIEW
-- Câu 1: Tạo một chỉ mục trên bảng players dựa trên hai thông tin: position, salary
create index idx_pos_sal
on players (position, salary);


-- Câu 2: Tạo một khung nhìn dữ liệu hiển thị: tên đội bóng, tổng số cầu thủ, tổng quỹ lương của đội bóng
-- trong đó không tính các cầu thủ có mức lương bằng 0
create view vw_infor_team
as select
	t.team_name,
    count(p.player_id),
    sum(p.salary)
from teams t
join players p on p.team_id = t.team_id
where p.salary > 0
group by t.team_id;

select * from vw_infor_team;

-- PHẦN 6: TRIGGER 
-- Câu 1: Viết một trigger sao cho khi thêm mới bản ghi vào bảng player_statistics mà: goals > 10
-- thì hệ thống tự động tăng lương của cầu thủ tương ứng thêm 5%.

Delimiter //
create trigger after_player_statistics_insert
after insert on player_statistics 
for each row

begin
	declare player_goals int;
	
    select ps.goals into player_goals
    from player_statistics ps
    join players p on ps.player_id = p.player_id
    where p.player_id = new.player_id;
    
    if player_goals > 10 then
		update players
		set salary = salary * 1.05
		where player_id = new.player_id;
	end if;
end //
Delimiter ;



-- PHẦN 7: STORED PROCEDURE
-- Câu 1: Viết một stored procedure nhận vào mã cầu thủ và trả về thông báo:
-- Excellent nếu số bàn thắng > 20
-- Good nếu số bàn thắng từ 10 đến 20
-- Average nếu số bàn thắng < 10

Delimiter //
create procedure type_player(
	in p_player_id int,
    out message varchar(20)
)

begin
	declare goals_of_player int;
    
    select ps.goals into goals_of_player
	from player_statistics ps
    join players p on ps.player_id = p.player_id
    where p.player_id = p_player_id;
    
    if goals_of_player > 20 then
		set message = 'Excellent';
	elseif goals_of_player between 10 and 20 then
		set message = 'Good';
	else
		set message = 'Average';
	end if;
end //
Delimiter ;

call type_player(1, @result);

select @result;


-- Câu 2

