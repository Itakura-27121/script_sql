--*************************************************************
--****** オブジェクト : View [VM_部門]
--****** 更新履歴 　　: 2011/07/16 新規作成 By 東嶋
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_部門') and sysstat & 0xf = 2)
	drop view VM_部門
GO



CREATE VIEW VM_部門

AS

SELECT M_部門.企業CD
      ,M_部門.店舗CD
      ,M_部門.部門CD
      ,M_部門.部門名称
      ,M_部門.部門ｶﾅ名称
      ,M_部門.ﾕｰｻﾞID
      ,M_部門.更新日付
  FROM M_部門
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO




