--*************************************************************
--****** オブジェクト : View [VA_日別時間売上DL]
--****** 更新履歴 　　: 2008/01/16 新規作成 By 大庭
--******          　　: Rev 19.7.23  No.18_055 宅配システム軽減税率対応(s-888) by 末永
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VA_日別ﾒﾆｭｰDL') and sysstat & 0xf = 2)
	drop view VA_日別ﾒﾆｭｰDL
GO


CREATE VIEW [dbo].[VA_日別ﾒﾆｭｰDL]

AS

select A_日別ﾒﾆｭｰF.企業CD,
       M_企業.企業名称,
       M_業態.業態CD,
       M_業態.業態名称,
       M_地区.地区CD,
       M_地区.地区名称,
       A_日別ﾒﾆｭｰF.店舗CD,
       M_店舗.店舗名称,
       A_日別ﾒﾆｭｰF.売上日,
       A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
       A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
       A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD,
       A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門名称,
       A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD,
       A_日別ﾒﾆｭｰF.ﾒﾆｭｰ名称,
       A_日別ﾒﾆｭｰF.数量,
       A_日別ﾒﾆｭｰF.売価,
       A_日別ﾒﾆｭｰF.原価,
       A_日別ﾒﾆｭｰF.売価金額,
       A_日別ﾒﾆｭｰF.原価金額,
       A_日別ﾒﾆｭｰF.店舗CD AS ASPIT店舗CD
       
from A_日別ﾒﾆｭｰF

inner join M_企業 
	on  A_日別ﾒﾆｭｰF.企業CD = M_企業.企業CD 
inner join M_店舗 
	on  A_日別ﾒﾆｭｰF.企業CD = M_店舗.企業CD 
	and A_日別ﾒﾆｭｰF.店舗CD = M_店舗.店舗CD
inner join M_業態 
	on  M_店舗.企業CD = M_業態.企業CD
	and M_店舗.業態CD = M_業態.業態CD
inner join M_地区
	on  M_店舗.企業CD = M_地区.企業CD
	and M_店舗.地区CD = M_地区.地区CD



GO


