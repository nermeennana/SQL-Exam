
use [Library]

-- 1. Write a query that displays Full name of an employee who has more than 3 letters in his/her First Name.
select CONCAT_WS(' ', Fname , Lname) as 'Full Name' 
from Employee
where len(Fname) > 3

-- _____________________________________________________

-- 2. Write a query to display the total number of Programming books available in the library with alias name ‘NO OF PROGRAMMING BOOKS’ 
select count(B.Cat_id) as 'NO OF PROGRAMMING BOOKS'
from Book B join Category C
on C.Id = B.Cat_id
where C.Cat_name = 'programming'

-- _____________________________________________________

-- 3. Write a query to display the number of books published by (HarperCollins) with the alias name 'NO_OF_BOOKS'. 
select count(B.Publisher_id) as 'NO_OF_BOOKS'
from Book B join Publisher P
on P.Id = B.Publisher_id
where P.Name = 'HarperCollins'

-- _____________________________________________________

-- 4. Write a query to display the User SSN and name, date of borrowing and due date of the User whose due date is before July 2022.
select U.SSN , U.User_Name , B.Borrow_date , B.Due_date
from Borrowing B join Users U
on U.SSN = B.User_ssn
where B.Due_date < '2022-07-01'

-- _____________________________________________________

-- 5. Write a query to display book title, author name and display in the following format,  
--' [Book Title] is written by [Author Name]. 
select CONCAT_WS(' ', B.Title , ' is written by ' , A.Name)
from Book B join Book_Author BA
on B.Id = BA.Book_id
join Author A
on A.Id = BA.Author_id

-- _____________________________________________________

-- 6. Write a query to display the name of users who have letter 'A' in their names.
select U.User_Name
from Users U
where U.User_Name like '%A%'

-- _____________________________________________________

-- 7. Write a query that display user SSN who makes the most borrowing.
select top 1 U.SSN , count(B.User_ssn)
from Users U join Borrowing B
on B.User_ssn = U.SSN
group by U.SSN
order by count(B.User_ssn) desc

-- _____________________________________________________

-- 8. Write a query that displays the total amount of money that each user paid for borrowing books. 
select B.User_ssn , sum(B.Amount)
from Borrowing B
group by B.User_ssn

-- _____________________________________________________

-- 9. write a query that displays the category which has the book that has the minimum amount of money for borrowing.
select top 1 Ca.Cat_name [Category]  
from Borrowing Bor join Book Bo
on Bo.Id = Bor.Book_id
join Category Ca
on Ca.Id = Bo.Cat_id
order by Bor.Amount asc

-- _____________________________________________________

-- 10.write a query that displays the email of an employee if it's not found, display address if it's not found, display date of birthday. 
select CONCAT_WS(' ', Fname, Lname), isnull(Email , isnull(Address, DOB))
from Employee 

-- _____________________________________________________

-- 11. Write a query to list the category and number of books in each category with the alias name 'Count Of Books'.
select B.Cat_id , count(B.Id) as 'Count Of Books'
from Book B
group by B.Cat_id

-- _____________________________________________________

-- 12. Write a query that display books id which is not found in floor num = 1 and shelf-code = A1.
select B.Id [Book ID]
from Book B join Shelf Sh
on Sh.Code = B.Shelf_code
where Sh.Floor_num != 1 and Sh.Code != 'A1'

-- _____________________________________________________

-- 13.Write a query that displays the floor number , Number of Blocks and number of employees working on that floor.
select F.Number [Floor Number] , F.Num_blocks [Number of Blocks] , count(E.Id) [Number of Employees working in the Floor]
from Employee E join Floor F
on F.Number = E.Floor_no
Group by F.Number , F.Num_blocks

-- _____________________________________________________

-- 14.Display Book Title and User Name to designate Borrowing that occurred within the period ‘3/1/2022’ and ‘10/1/2022’.
select BO.Title [Book Title] , U.User_Name [User Name]
from Borrowing B join Book BO
on BO.Id = B.Book_id
join Users U
on U.SSN = B.User_ssn
where B.Borrow_date between '3/1/2022' and '10/1/2022'

-- _____________________________________________________

-- 15.Display Employee Full Name and Name Of his/her Supervisor as Supervisor Name.
select CONCAT_WS(' ', E.Fname, E.Lname) as 'Employee Name' , CONCAT_WS(' ', S.Fname, S.Lname) as 'Supervisor Name'
from Employee E join Employee S
on S.Super_id = E.Id

-- _____________________________________________________

-- 16.Select Employee name and his/her salary but if there is no salary display Employee bonus.
select CONCAT_WS(' ', Fname, Lname) as 'Employee Name' , isnull(Salary, Bouns)
from Employee 

-- _____________________________________________________

-- 17.Display max and min salary for Employees.
select Max(Salary) as 'Maximum Salary' , Min(Salary) as 'Minimum Salary'
from Employee

-- _____________________________________________________

-- 18.Write a function that take Number and display if it is even or odd.
GO
create or alter function CheckIfNumberIsEvenOrOdd (@num int)
returns varchar(20) --Signature
begin
        Declare @result varchar(20)

        if @num % 2 = 0
		select @result = 'The number is even'
		else
		select @result = 'The number is odd'

		return  @result
end

GO

select dbo.CheckIfNumberIsEvenOrOdd(5)  as result

-- _____________________________________________________

-- 19.write a function that take category name and display Title of books in that category 
GO
create or alter function BooksInSpecificCategory (@CategoryName varchar(20))
returns table 
as 
    return (
	          select  B.Title as 'Books title'
			  from Book B join Category C
			  on C.Id = B.Cat_id
	          where C.Cat_name = @CategoryName
	       )

GO

select * from dbo.BooksInSpecificCategory('sociology')

-- _____________________________________________________

-- 20. write a function that takes the phone of the user and displays Book Title , user-name,  amount of money and due-date. 
GO
create or alter function BorrowingDetails (@Phone varchar(20))
returns table 
as 
    return (
	          select  B.Title as 'Books title', U.User_Name as 'User name' , Bo.Amount , Bo.Due_date
			  from Borrowing Bo join Book B
			  on B.Id = Bo.Book_Id
			  join Users U
			  on U.SSN = Bo.User_ssn
			  join User_phones UP
			  on U.SSN = UP.User_ssn
			  where UP.Phone_num = @Phone
	          
	       )

GO

select * from dbo.BorrowingDetails ('0102585555')

-- _____________________________________________________

-- 21.Write a function that take user name and check if it's duplicated return Message in the following format ([User Name] is Repeated [Count] times) if it's not duplicated display msg with this format [user name] is not duplicated,if it's not Found Return [User Name] is Not Found.
GO
create or alter function CheckIfUserNameDuplicated (@Name Varchar(20))
returns varchar(20) --Signature
begin
        Declare @result varchar(20)
		Declare @count int

		select @count = count(User_Name)
		from Users
		where User_Name = @Name

        if @count > 1
		select @result = CONCAT_WS(' ' ,@Name, ' is Repeated ', @count , ' times.')

		else if @count = 1
		select @result = CONCAT_WS(' ' ,@Name, ' is not duplicated.')

		else
		select @result = CONCAT_WS(' ' ,@Name, ' is Not Found.')

		return  @result
end

GO

select dbo.CheckIfUserNameDuplicated('Nana')  as result

-- _____________________________________________________

-- 22.Create a scalar function that takes date and Format to return Date With That Format.
GO
create or alter function FormatedData (@data date , @Format varchar(20))
returns varchar(20) --Signature
as
begin
        Declare @result varchar(20)

        select @result = format(@data , @Format)

		return  @result
end

GO

select dbo.FormatedData('2042-11-15', 'dd/MM/yyyy')  as FormatedData

-- _____________________________________________________

-- 23.Create a stored procedure to show the number of books per Category.
GO
create procedure NumberOfBooksPerCategory @Category varchar(30)
as 
begin 
       select count(B.Cat_id)
	   from Book B join Category C
	   on C.Id = B.Cat_id
	   where  C.Cat_name = @Category


end
GO

exec NumberOfBooksPerCategory 'sociology'

-- _____________________________________________________

-- 24.Create a stored procedure that will be used in case there is an old manager who has left the floor and a new one becomes his replacement. The procedure should take 3 parameters (old Emp.id, new Emp.id and the floor number) and it will be used to update the floor table. 
GO
create procedure UpdateFloorTable @OldEmp int , @newEmp int , @FloorNum int
as 
begin 
        Update Floor
		set MG_ID = @newEmp
		where MG_ID = @OldEmp and Number = @FloorNum
end
GO

exec UpdateFloorTable 2 , 3 , 1

-- _____________________________________________________

-- 25.Create a view AlexAndCairoEmp that displays Employee data for users who live in Alex or Cairo. 
GO
create view AlexAndCairoEmp as
--select E.*
--from Users U join Employee E
--on E.Id = U.Emp_id
--where 

select *
from Employee
where Address = 'Alex' or Address = 'Cairo'

Go

select * from AlexAndCairoEmp

-- _____________________________________________________

-- 26.create a view "V2" That displays number of books per shelf.
GO

create or alter view V2 as
select Shelf_code, count(*) as NumOfBooks
from Book
group by Shelf_code

GO

select * from V2

-- _____________________________________________________

-- 27.create a view "V3" That display  the shelf code that have maximum number of  books using the previous view "V2".
GO
create or alter view V3 as
select Top 1 Shelf_code , NumOfBooks
from V2
order by NumOfBooks desc

GO

select * from V3

-- _____________________________________________________

-- 28.Create a table named ‘ReturnedBooks’ With the Following Structure : then create A trigger that instead of inserting the data of returned book checks if the return date is the due date  or not if not so the user must pay a fee and it will be 20% of the amount that was paid before. 
create table ReturnedBooks
(
SNN int , 
Book_id int,
Due_Date date,
Return_Date date,
Fees decimal(10, 2)
)

GO
create or alter trigger CheckDate
on ReturnedBooks
instead of insert
as
     select B.Amount * 0.2 as 'fees'
	 from ReturnedBooks R join Borrowing B
	 on B.Book_Id = R.Book_id
	 where R.Return_Date > R.Due_Date

GO
-- _____________________________________________________

-- 29.In the Floor table insert new Floor With Number of blocks 2 , employee with SSN = 20 as a manager for this Floor,The start date for this manager is Now. Do what is required if you know that : Mr.Omar Amr(SSN=5) moved to be the manager of the new Floor (id = 7), and they give Mr. Ali Mohamed(his SSN =12) His position .
declare @count int
select @count =  count(*)+1 from Floor

insert into Floor (Number, Num_blocks , MG_ID, Hiring_Date)
values(@count, 2, 20 , getdate())

update Floor
set MG_ID = 12,
Hiring_Date = GETDATE()
where MG_ID = 5

update Floor
set MG_ID = 5,
Hiring_Date = GETDATE()
where Number = 7

-- _____________________________________________________

-- 30.Create view name (v_2006_check)  that will display Manager id, Floor Number where he/she works , Number of Blocks and the Hiring Date which must be from the first of March and the end of May 2022.this view will be used to insert data so make sure that the coming new data must match the condition then try to insert this 2 rows and Mention What will happen
GO
create or alter view v_2006_check as
select *
from Floor
where Hiring_Date between '2022-3-1' and '2022-5-31'
GO

insert into v_2006_check (Number,Num_blocks,MG_ID,Hiring_Date)
values(6,2,2,'2023-8-7')

insert into v_2006_check (Number,Num_blocks,MG_ID,Hiring_Date)
values(8,1,4,'2022-03-10')

-- Note: the two inserstion give an error because the date is out of the range so i changed on of them
-- After the changing it also gives an error because the number of the floor is already exixts so i changed it too, it works!!


-- _____________________________________________________

-- 31.Create a trigger to prevent anyone from Modifying or Delete or Insert in the Employee table ( Display a message for user to tell him that he can’t take any action with this Table).
GO
create or alter trigger PreventAnyUpdatingInEmployee 
on Employee
instead of Update , delete, insert 
as 
        select 'You can''t take any action with Employee table'
GO

Update Employee
set Id = 4
where Id = 3

-- _____________________________________________________

-- 32.Testing Referential Integrity , Mention What Will Happen When:  

-- A. Add a new User Phone Number with User_SSN = 50 in User_Phones Table
insert into User_phones(User_ssn,Phone_num)
values(50, '356456546')
-- Note: no user with id = 50 exists

-- B. Modify the employee id 20 in the employee table to 21
drop trigger PreventAnyUpdatingInEmployee

Update Employee
set Id = 21
where Id = 20
-- Note: can't update because the id is identity

-- C. Delete the employee with id 1 
delete from Employee
where Id = 1
-- Note: gives an error because table borrowing has a foreign key column with is employee id

-- D. Delete the employee with id 12
delete from Employee
where Id = 12
-- Note: the error because of the same reason in point C

-- E. Create an index on column (Salary) that allows you to cluster the data in table Employee. 
create clustered index IX_Employee_Salary
on Employee(Salary)
-- Note: gives an error due to existing clustered index

-- _____________________________________________________

-- 33.Try to Create Login With Your Name And give yourself access Only to Employee and Floor tables then allow this login to select and insert data into tables and deny Delete and update (Don't Forget To take screenshot to every step).
create login Nermeen
with password = 'try33'
use [Library]
create user Nermeen for login Nermeen

grant select, insert on Employee to Nermeen
grant select, insert on Floor to Nermeen

deny delete, update on Employee to Nermeen
deny delete, update on Floor to Nermeen


drop login Nermeen


