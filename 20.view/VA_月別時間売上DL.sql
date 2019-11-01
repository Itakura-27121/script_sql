--*************************************************************
--****** オブジェクト : View [VA_月別時間売上DL]
--****** 更新履歴 　　: 2008/01/16 新規作成 By 大庭
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VA_月別時間売上DL') and sysstat & 0xf = 2)
	drop view VA_月別時間売上DL
GO

CREATE VIEW VA_月別時間売上DL

AS

select A_月別時間売上F.企業CD,
	   M_企業.企業名称,
	   M_業態.業態CD,
	   M_業態.業態名称,
	   M_地区.地区CD,
	   M_地区.地区名称,
	   A_月別時間売上F.店舗CD,
	   M_店舗.店舗名称,
	   A_月別時間売上F.売上年月,
	   A_月別時間売上F.売上年度,
	   A_月別時間売上F.時間,
	   A_月別時間売上F.分,
	   A_月別時間売上F.O組数,
	   A_月別時間売上F.O客数,
	   A_月別時間売上F.O金額,
	   A_月別時間売上F.S組数,
	   A_月別時間売上F.S客数,
	   A_月別時間売上F.S金額,	
	   A_月別時間売上F.売上件数,
	   A_月別時間売上F.店舗CD AS ASPIT店舗CD     

from A_月別時間売上F

inner join M_企業 
	on  A_月別時間売上F.企業CD = M_企業.企業CD 
inner join M_店舗 
	on  A_月別時間売上F.企業CD = M_店舗.企業CD 
	and A_月別時間売上F.店舗CD = M_店舗.店舗CD
inner join M_業態 
	on  M_店舗.企業CD = M_業態.企業CD
	and M_店舗.業態CD = M_業態.業態CD
inner join M_地区
	on  M_店舗.企業CD = M_地区.企業CD
	and M_店舗.地区CD = M_地区.地区CD

GO



 