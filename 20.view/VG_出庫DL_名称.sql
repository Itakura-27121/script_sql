--*************************************************************
--****** オブジェクト : View [VG_出庫DL_名称]
--****** 更新履歴 　　: 2011/12/08 新規作成 By 酒匂
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VG_出庫DL_名称') and sysstat & 0xf = 2)
	drop view VG_出庫DL_名称
GO

CREATE VIEW VG_出庫DL_名称

AS

SELECT ID
      ,G_出庫F.企業CD
      ,G_出庫F.店舗CD
      ,部門CD
      ,出庫日
      ,出庫区分
      ,ﾒﾆｭｰCD
      ,G_出庫F.企業食材CD
      ,M_企業食材.企業食材名称
      ,出庫数量
      ,出庫金額
      ,出庫単価
      ,G_出庫F.更新日付

  FROM G_出庫F

  LEFT JOIN M_企業食材
	ON  G_出庫F.企業CD = M_企業食材.企業CD 
	AND G_出庫F.企業食材CD = M_企業食材.企業食材CD 


GO







 