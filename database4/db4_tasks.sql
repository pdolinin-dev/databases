/*
 * Задача 1
 */
with recursive subordinates as (
    select 
        employeeid,
        name,
        managerid,
        departmentid,
        roleid
    from employees
    where employeeid = 1
    
    union all
    
    select 
        e.employeeid,
        e.name,
        e.managerid,
        e.departmentid,
        e.roleid
    from employees e
    inner join subordinates s on e.managerid = s.employeeid
)
select 
    sub.employeeid,
    sub.name,
    sub.managerid,
    d.departmentname,
    r.rolename,
    proj_agg.projects,
    task_agg.tasks
from subordinates sub
left join departments d on sub.departmentid = d.departmentid
left join roles r on sub.roleid = r.roleid
left join (
    select 
        p.departmentid, 
        string_agg(p.projectname, ', ' order by p.projectname) as projects
    from projects p
    group by p.departmentid
) proj_agg on sub.departmentid = proj_agg.departmentid
left join (
    select 
        t.assignedto, 
        string_agg(t.taskname, ', ' order by t.taskname) as tasks
    from tasks t
    group by t.assignedto
) task_agg on sub.employeeid = task_agg.assignedto
order by sub.name asc;

/*
 * Задача 2
 */
with recursive subordinates as (
    select 
        employeeid,
        name,
        managerid,
        departmentid,
        roleid
    from employees
    where employeeid = 1

    union all

    select 
        e.employeeid,
        e.name,
        e.managerid,
        e.departmentid,
        e.roleid
    from employees e
    inner join subordinates s on e.managerid = s.employeeid
),
projectagg as (
    select 
        departmentid,
        string_agg(projectname, ', ' order by projectname) as projects
    from projects
    group by departmentid
),
taskagg as (
    select 
        assignedto,
        string_agg(taskname, ', ' order by taskname) as tasks,
        count(*) as taskcount
    from tasks
    group by assignedto
),
directreports as (
    select 
        managerid,
        count(*) as directreportcount
    from employees
    where managerid is not null
    group by managerid
)

select 
    sub.employeeid,
    sub.name,
    sub.managerid,
    d.departmentname,
    r.rolename,
    pa.projects,
    ta.tasks,
    coalesce(ta.taskcount, 0) as totaltasks,
    coalesce(dr.directreportcount, 0) as directsubordinatescount
from subordinates sub
left join departments d on sub.departmentid = d.departmentid
left join roles r on sub.roleid = r.roleid
left join projectagg pa on sub.departmentid = pa.departmentid
left join taskagg ta on sub.employeeid = ta.assignedto
left join directreports dr on sub.employeeid = dr.managerid
order by sub.name asc;

/*
 * Задача 3
 */
with recursive allsubordinates as (
    select 
        managerid,
        employeeid
    from employees
    where managerid is not null

    union all

    select 
        a.managerid,
        e.employeeid
    from allsubordinates a
    join employees e on e.managerid = a.employeeid
),
managercounts as (
    select 
        managerid,
        count(*) as totalsubordinates
    from allsubordinates
    group by managerid
),
deptprojects as (
    select 
        departmentid,
        string_agg(projectname, ', ' order by projectname) as projectslist
    from projects
    group by departmentid
),
emptasks as (
    select 
        assignedto,
        string_agg(taskname, ', ' order by taskname) as taskslist
    from tasks
    group by assignedto
)

select 
    emp.employeeid,
    emp.name,
    emp.managerid,
    dept.departmentname,
    role.rolename,
    dp.projectslist as projects,
    et.taskslist as tasks,
    mc.totalsubordinates
from employees emp
join managercounts mc on emp.employeeid = mc.managerid
left join departments dept on emp.departmentid = dept.departmentid
left join roles role on emp.roleid = role.roleid
left join deptprojects dp on emp.departmentid = dp.departmentid
left join emptasks et on emp.employeeid = et.assignedto
order by emp.name asc;