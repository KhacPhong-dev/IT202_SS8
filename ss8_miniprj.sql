create database HospitalDB;
use HospitalDB;

create table Patients(
    patient_id varchar(10) primary key,
    patient_name varchar(100) not null,
    patient_dob date not null,
    patient_phone varchar(15) unique,
    patient_address varchar(100) not null
);

create table Doctors(
    doctor_id varchar(10) primary key,
    doctor_name varchar(100) not null,
    doctor_specialty varchar(100) not null,
    doctor_experience int check(doctor_experience >= 0),
    doctor_status bit default(1)
);

create table Appointments(
    app_id varchar(10) primary key,
    patient_id varchar(10) not null,
    doctor_id varchar(10) not null,
    app_date date not null,
    app_cost decimal(12,0) check(app_cost >= 0),
    app_status enum('Pending','Completed','Cancelled'),
    
    foreign key(patient_id) references Patients(patient_id),
    foreign key(doctor_id) references Doctors(doctor_id)
);

create table Prescriptions(
    pres_id int primary key auto_increment,
    app_id varchar(10) unique,
    pres_medicine_details varchar(255),
    pres_total_meds_cost decimal(12,0) check(pres_total_meds_cost >= 0),

    foreign key(app_id) references Appointments(app_id)
);
insert into Patients
values
('BN001','Nguyễn Thị Hà','2000-05-15','0901111222','Hà Nội'),
('BN002','Trần Thu Bình','1998-08-20','0912222333','Hải Phòng'),
('BN003','Lê Văn Chiến','1999-07-26','0983333444','Hà Nội'),
('BN004','Nguyễn Xuân Bách','1998-03-31','0964444555','Đà Nẵng'),
('BN005','Trần Minh Cường','1995-02-19','0975555666','Hà Nội');

insert into Doctors
values
('BS001','Nguyễn Lân Việt','Tim mạch',18,1),
('BS002','Trần Ngọc Lương','Ngoại khoa',15,1),
('BS003','Nguyễn Chấn Hùng','Ung Bướu',16,0),
('BS004','Nguyễn Văn Liệu','Thần Kinh',13,1),
('BS005','Nguyễn Viết Tiến','Phụ khoa',12,1);

insert into Appointments
values
('PK001','BN001','BS001','2026-05-13',500000,'Completed'),
('PK002','BN002','BS002','2026-04-16',300000,'Completed'),
('PK003','BN001','BS003','2026-03-29',700000,'Completed'),
('PK004','BN003','BS001','2026-05-13',400000,'Pending'),
('PK005','BN004','BS004','2026-04-12',200000,'Cancelled'),
('PK006','BN002','BS002','2026-05-08',300000,'Completed');

insert into Prescriptions(app_id,pres_medicine_details,pres_total_meds_cost)
values
('PK001','Aspirin, Beta-blocker',1500000),
('PK002','Vitamin C, Paracetamol',130000),
('PK003','Neurobion, Ginkgo Biloba',3500000);

-- II.1. Tăng chi phí khám thêm 50,000 cho bác sĩ Tim mạch
update Appointments a
join Doctors d
on a.doctor_id = d.doctor_id
set a.app_cost = a.app_cost + 50000
where d.doctor_specialty = 'Tim mạch';

-- II.2.Xóa bác sĩ Nguyễn Lân Việt
delete from Doctors
where doctor_name = 'Nguyễn Lân Việt';
-- nếu không xóa được
update Doctors
set doctor_status = 0
where doctor_name = 'Nguyễn Lân Việt';
-- xóa giả để status đã ngừng hđ

-- III
-- 1.Phiếu khám Completed
select app_id,doctor_id,app_date,app_cost
from Appointments
where app_status = 'Completed'
order by app_date desc;
-- 2.Tìm bệnh nhân ở Hà Nội và số bắt đầu 090
select patient_id,patient_phone,patient_name
from Patients
where patient_address = 'Hà Nội'
and patient_phone like '090%';
-- 3.Lấy 3 người tiếp theo sau 2 người đầu
select patient_id,patient_name,patient_dob
from Patients
limit 3 offset 2;
-- IV
-- 1.Hóa đơn viện phí
select p.patient_id,p.patient_name,d.doctor_name,
a.app_cost +case
				when pr.pres_total_meds_cost is null then 0
				else pr.pres_total_meds_cost
			end as total_payment
from Patients p
join Appointments a
on p.patient_id = a.patient_id
join Doctors d
on a.doctor_id = d.doctor_id
left join Prescriptions pr
on a.app_id = pr.app_id;
-- 2.KPI bác sĩ
select d.doctor_id,d.doctor_name,count(a.app_id) as total_appointments,
sum(
	a.app_cost +
	case
	when pr.pres_total_meds_cost is null then 0
	else pr.pres_total_meds_cost
	end
) as total_revenue
from Doctors d
join Appointments a
on d.doctor_id = a.doctor_id
left join Prescriptions pr
on a.app_id = pr.app_id
group by d.doctor_id, d.doctor_name
having count(a.app_id) >= 2;
-- 3.Phiếu khám completed nhưng chưa kê đơn
select a.app_id,a.patient_id,a.app_date
from Appointments a
left join Prescriptions pr
on a.app_id = pr.app_id
where a.app_status = 'Completed'
and pr.app_id is null;
-- V
-- 1. Bác sĩ có kinh nghiệm lớn hơn trung bình
select doctor_id,doctor_name,doctor_experience
from Doctors
where doctor_experience >(select avg(doctor_experience)from Doctors);
-- 2. Bệnh nhân có phiếu khám Pending
select distinct p.patient_id,p.patient_name,p.patient_phone
from Patients p
join Appointments a
on p.patient_id = a.patient_id
where a.app_status = 'Pending';
-- 3. Phiếu khám có chi phí cao nhất
select p.patient_name,d.doctor_name,a.app_date,a.app_cost
from Appointments a
join Patients p
on a.patient_id = p.patient_id
join Doctors d
on a.doctor_id = d.doctor_id
where a.app_cost =(select max(app_cost)from Appointments);
-- 4. Bệnh nhân chi trả nhiều nhất
