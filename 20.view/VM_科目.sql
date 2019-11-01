--*************************************************************
--****** オブジェクト : View [VM_科目]
--****** 更新履歴 　　: 2008/01/26 新規作成 By 大庭
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_科目') and sysstat & 0xf = 2)
	drop view VM_科目
GO



CREATE VIEW VM_科目

AS

SELECT M_科目.企業CD
      ,科目CD
      ,集計区分
      ,集計科目CD
      ,科目名称
      ,経費区分
      ,予算区分
      ,人件費区分
      ,行番号
      ,利率
      ,M_科目.ﾕｰｻﾞID
      ,M_科目.更新日付
  FROM M_科目
  where 企業CD in 
( select distinct 企業CD from  M_宅配ｼｽﾃﾑ管理 )

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO




