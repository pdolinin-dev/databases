-- Задача 1
select v.maker, m.model from Motorcycle m
join Vehicle v on v.model = m.model 
where m.horsepower > 150
	and m.price < 20000
	and m."type" = 'Sport'
order by m.horsepower desc;

-- Задача 2
select v.maker, v.model, c.horsepower, c.engine_capacity, v."type"
from Vehicle v
join Car c on c.model = v.model
where c.horsepower > 150
	and c.engine_capacity < 3
	and c.price < 35000
union all
select v.maker, v.model, m.horsepower, m.engine_capacity, v."type"
from Vehicle v
join Motorcycle m on m.model = v.model
where m.horsepower > 150
	and m.engine_capacity < 1.5
	and m.price < 20000
union all
select v.maker, v.model, null as horsepower, null as engine_capacity, v."type"
from Vehicle v
join Bicycle b on b.model = v.model
where b.gear_count > 18
	and b.price < 4000
order by horsepower desc nulls last;