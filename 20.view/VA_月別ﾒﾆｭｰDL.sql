--*************************************************************
--****** オブジェクト : View [VA_月別ﾒﾆｭｰDL]
--****** 更新履歴 　　: 2008/01/16 新規作成 By 大庭
--******          　　: Rev 19.7.23  No.18_055 宅配システム軽減税率対応(s-888) by 末永
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VA_月別ﾒﾆｭｰDL') and sysstat & 0xf = 2)
	drop view VA_月別ﾒﾆｭｰDL
GO

CREATE VIEW VA_月別ﾒﾆｭｰDL

AS

select A_月別ﾒﾆｭｰF.企業CD,
       M_企業.企業名称,
       M_業態.業態CD,
       M_業態.業態名称,
       M_地区.地区CD,
       M_地区.地区名称,
       A_月別ﾒﾆｭｰF.店舗CD,
       M_店舗.店舗名称,
       A_月別ﾒﾆｭｰF.売上年月,
       A_月別ﾒﾆｭｰF.売上年度,
       A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
       A_月別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
       A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
       A_月別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
       A_月別ﾒﾆｭｰF.ﾒﾆｭｰCD,
       A_月別ﾒﾆｭｰF.ﾒﾆｭｰ名称,
       A_月別ﾒﾆｭｰF.数量,
       A_月別ﾒﾆｭｰF.売価,
       A_月別ﾒﾆｭｰF.原価,
       A_月別ﾒﾆｭｰF.売価金額,
       A_月別ﾒﾆｭｰF.原価金額,
       A_月別ﾒﾆｭｰF.売上件数,
	   A_月別ﾒﾆｭｰF.店舗CD AS ASPIT店舗CD
       
from A_月別ﾒﾆｭｰF

inner join M_企業 
	on  A_月別ﾒﾆｭｰF.企業CD = M_企業.企業CD 
inner join M_店舗 
	on  A_月別ﾒﾆｭｰF.企業CD = M_店舗.企業CD 
	and A_月別ﾒﾆｭｰF.店舗CD = M_店舗.店舗CD
inner join M_業態 
	on  M_店舗.企業CD = M_業態.企業CD
	and M_店舗.業態CD = M_業態.業態CD
inner join M_地区
	on  M_店舗.企業CD = M_地区.企業CD
	and M_店舗.地区CD = M_地区.地区CD


GO



 