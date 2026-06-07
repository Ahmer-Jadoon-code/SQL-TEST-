use NEXT_COLA_OLTP;

--Q1
select TOP 5
    c.CustomerID,
    c.Name AS CustomerName,
    sum(so.TotalAmount) as TotalSpent
from customer c
join salesorder so
    on c.CustomerID = so.CustomerID
group by
    c.CustomerID,
    c.Name
order by TotalSpent desc;

--Q2

select
    s.SupplierID,
    s.Name AS SupplierName,
    count( pod.ProductID) as ProductCount
from supplier s
join purchaseorder po
    on s.SupplierID = po.SupplierID
join purchaseorderdetail pod
    on po.OrderID = pod.OrderID
group by
    s.SupplierID,
    s.Name
having count(distinct pod.ProductID) > 10
order by ProductCount desc;

--Q3
select
    p.ProductID,
    p.Name AS ProductName,
    SUM(sod.Quantity) as TotalOrderQuantity
from product p
join salesorderdetail sod
    on p.ProductID = sod.ProductID
left join returndetail rd
    on p.ProductID = rd.ProductID
where rd.ProductID IS NULL
group by
    p.ProductID,
    p.Name
order by TotalOrderQuantity desc;

--Q4
select
    c.CategoryID,
    c.Name AS CategoryName,
    p.Name AS ProductName,
    p.Price
from product p
join category c
    on p.CategoryID = c.CategoryID
where p.Price = (
    select max(p2.Price)
    from product p2
    where p2.CategoryID = p.CategoryID
);

--Q5
select
    so.orderid,
    c.name as customername,
    p.name as productname,
    cat.name as categoryname,
    s.name as suppliername,
    sod.quantity
from salesorder so
join customer c
    on so.customerid = c.customerid
join salesorderdetail sod
    on so.orderid = sod.orderid
join product p
    on sod.productid = p.productid
join category cat
    on p.categoryid = cat.categoryid
join purchaseorderdetail pod
    on p.productid = pod.productid
join purchaseorder po
    on pod.orderid = po.orderid
join supplier s
    on po.supplierid = s.supplierid;



--Q6

    select
    sh.shipmentid,
    w.warehouseid as warehousename,
    e.name as managername,
    p.name as productname,
    sd.quantity as quantityshipped,
    sh.trackingnumber
from shipment sh
join warehouse w
    on sh.warehouseid = w.warehouseid
join employee e
    on w.managerid = e.employeeid
join shipmentdetail sd
    on sh.shipmentid = sd.shipmentid
join product p
    on sd.productid = p.productid
order by sh.shipmentid;

--Q7
select *
from (
    select
        c.customerid,
        c.name as customername,
        so.orderid,
        so.totalamount,
        rank() over (
            partition by c.customerid
            order by so.totalamount desc
        ) as orderrank
    from customer c
    join salesorder so
        on c.customerid = so.customerid
) ranked_orders
where orderrank <= 3
order by customerid, orderrank; 

--Q8
select
    p.productid,
    p.name as productname,
    so.orderid,
    so.orderdate,
    sod.quantity,

    lag(sod.quantity) over (
        partition by p.productid
        order by so.orderdate
    ) as prevquantity,

    lead(sod.quantity) over (
        partition by p.productid
        order by so.orderdate
    ) as nextquantity

from salesorderdetail sod
join salesorder so
    on sod.orderid = so.orderid
join product p
    on sod.productid = p.productid
order by p.productid, so.orderdate;

--Q9
create view vw_customerordersummary as
select
    c.customerid,
    c.name as customername,
    count(so.orderid) as totalorders,
    coalesce(sum(so.totalamount), 0) as totalamountspent,
    max(so.orderdate) as lastorderdate
from customer c
left join salesorder so
    on c.customerid = so.customerid
group by c.customerid, c.name;

select * from vw_customerordersummary;

--Q10

create procedure sp_getsuppliersales
    @supplierid int
as
begin
    select
        s.supplierid,
        s.name as suppliername,
        sum(sod.quantity * p.price) as totalsales
    from supplier s
    join purchaseorder po
        on s.supplierid = po.supplierid
    join purchaseorderdetail pod
        on po.orderid = pod.orderid
    join product p
        on pod.productid = p.productid
    join salesorderdetail sod
        on p.productid = sod.productid
    where s.supplierid = @supplierid
    group by
        s.supplierid,
        s.name;
end;
go
exec sp_getsuppliersales 1;