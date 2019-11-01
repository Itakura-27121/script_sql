--*************************************************************
--****** オブジェクト : ビュー [VA_日別実働時間]
--****** 更新履歴 　　: 2007/04/16 月別実働の集計時に日別実働、日別売上のどちらか更新日付が新しいほうを使用するように変更 yamamura.
--****** 
--*************************************************************

if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VA_日別実働時間]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VA_日別実働時間]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE VIEW VA_日別実働時間 

AS

SELECT
	B_日別実働時間F.企業CD,
	B_日別実働時間F.年月日,
	B_日別実働時間F.年度,
	B_日別実働時間F.店舗CD,
	B_日別実働時間F.部署CD,
	B_日別実働時間F.人数,
	B_日別実働時間F.実労働時間,
	B_日別実働時間F.応援時間IN,
	B_日別実働時間F.応援時間OUT,
	B_日別実働時間F.人件費,
	CASE WHEN B_日別実働時間F.更新日付<A_日別売上F.更新日付 THEN A_日別売上F.更新日付 ELSE B_日別実働時間F.更新日付 END 更新日付
FROM B_日別実働時間F
inner join
(select * from A_日別売上F where 純売上 != 0
) as A_日別売上F
on
B_日別実働時間f.企業CD = A_日別売上F.企業CD
and B_日別実働時間f.店舗CD = A_日別売上F.店舗CD
and B_日別実働時間f.年月日 = A_日別売上F.売上日

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

