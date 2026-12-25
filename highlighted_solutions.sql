-- ============================================================================
-- LeetCode SQL 50 Study Plan — Top 10 Highlighted MySQL Solutions
-- Author: Sameer Balgar (@sameerbalgar)
-- LeetCode: https://leetcode.com/u/sameer-balgar/
-- ============================================================================


-- ----------------------------------------------------------------------------
-- 1. 185. Department Top Three Salaries (Hard)
-- Concept: Correlated subquery counting distinct higher salaries per dept
-- ----------------------------------------------------------------------------
select d.name as Department,
       e.name as Employee,
       e.salary as Salary
from Employee e
join Department d
  on e.departmentId = d.id
where 3 > (
    select count(distinct e2.salary)
    from Employee e2
    where e2.departmentId = e.departmentId
      and e2.salary > e.salary
);


-- ----------------------------------------------------------------------------
-- 2. 1321. Restaurant Growth (Medium)
-- Concept: 7-day rolling sum and moving average using correlated subqueries
-- ----------------------------------------------------------------------------
select c.visited_on,
       (
           select sum(amount)
           from Customer
           where visited_on between date_sub(c.visited_on, interval 6 day) and c.visited_on
       ) as amount,
       round(
           (
               select sum(amount) / 7
               from Customer
               where visited_on between date_sub(c.visited_on, interval 6 day) and c.visited_on
           ),
           2
       ) as average_amount
from Customer c
where c.visited_on >= (
    select date_add(min(visited_on), interval 6 day)
    from Customer
)
group by c.visited_on
order by c.visited_on asc;


-- ----------------------------------------------------------------------------
-- 3. 1174. Immediate Food Delivery II (Medium)
-- Concept: Conditional aggregation + tuple subquery for first order date
-- ----------------------------------------------------------------------------
select round(avg(if(order_date = customer_pref_delivery_date, 1, 0)) * 100, 2) as immediate_percentage
from Delivery
where (customer_id, order_date) in (
    select customer_id, min(order_date)
    from Delivery
    group by customer_id
);


-- ----------------------------------------------------------------------------
-- 4. 1934. Confirmation Rate (Medium)
-- Concept: left join + avg(if(...)) to handle users with zero confirmations
-- ----------------------------------------------------------------------------
select Signups.user_id,
       round(avg(if(Confirmations.action = 'confirmed', 1, 0)), 2) as confirmation_rate
from Signups
left join Confirmations
  on Signups.user_id = Confirmations.user_id
group by Signups.user_id;


-- ----------------------------------------------------------------------------
-- 5. 1204. Last Person to Fit in the Bus (Medium)
-- Concept: Cumulative running sum via self-join (q1.turn >= q2.turn) + having
-- ----------------------------------------------------------------------------
select q1.person_name
from Queue q1
join Queue q2
  on q1.turn >= q2.turn
group by q1.turn, q1.person_name
having sum(q2.weight) <= 1000
order by q1.turn desc
limit 1;


-- ----------------------------------------------------------------------------
-- 6. 1164. Product Price at a Given Date (Medium)
-- Concept: union + tuple subquery + default price fallback with not in
-- ----------------------------------------------------------------------------
select product_id,
       new_price as price
from Products
where (product_id, change_date) in (
    select product_id, max(change_date)
    from Products
    where change_date <= '2019-08-16'
    group by product_id
)
union
select product_id,
       10 as price
from Products
where product_id not in (
    select product_id
    from Products
    where change_date <= '2019-08-16'
);


-- ----------------------------------------------------------------------------
-- 7. 626. Exchange Seats (Medium)
-- Concept: case when row-swapping logic handling odd last ID edge case
-- ----------------------------------------------------------------------------
select case
           when id % 2 = 1 and id = (select max(id) from Seat) then id
           when id % 2 = 1 then id + 1
           else id - 1
       end as id,
       student
from Seat
order by id asc;


-- ----------------------------------------------------------------------------
-- 8. 176. Second Highest Salary (Medium)
-- Concept: Scalar subquery with max() so no second salary cleanly returns NULL
-- ----------------------------------------------------------------------------
select max(salary) as SecondHighestSalary
from Employee
where salary < (select max(salary) from Employee);


-- ----------------------------------------------------------------------------
-- 9. 196. Delete Duplicate Emails (Easy)
-- Concept: In-place delete using a self-join while keeping the lowest id
-- ----------------------------------------------------------------------------
delete p1
from Person as p1
join Person as p2
  on p1.email = p2.email
 and p1.id > p2.id;


-- ----------------------------------------------------------------------------
-- 10. 1517. Find Users With Valid E-Mails (Easy)
-- Concept: Case-sensitive regex matching with regexp_like(..., 'c')
-- ----------------------------------------------------------------------------
select user_id,
       name,
       mail
from Users
where regexp_like(mail, '^[A-Za-z][A-Za-z0-9_.-]*@leetcode\\.com$', 'c');
