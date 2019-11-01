--*************************************************************
--****** オブジェクト : View [VG_食材廃棄DL_名称]
--****** 更新履歴 　　: 2011/12/08 新規作成 By 酒匂
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VG_食材廃棄DL_名称') and sysstat & 0xf = 2)
	drop view VG_食材廃棄DL_名称
GO

CREATE VIEW VG_食材廃棄DL_名称

AS

SELECT ID
      ,G_食材廃棄F.企業CD
      ,G_食材廃棄F.店舗CD
      ,部門CD
      ,廃棄日
      ,G_食材廃棄F.廃棄区分
      ,ﾒﾆｭｰ区分
      ,ﾒﾆｭｰCD
      ,G_食材廃棄F.企業食材CD
      ,M_企業食材.企業食材名称
      ,G_食材廃棄F.廃棄理由CD
      ,M_廃棄理由.廃棄理由名称
      ,廃棄数量
      ,廃棄金額
      ,廃棄単価
      ,G_食材廃棄F.ﾕｰｻﾞID
      ,G_食材廃棄F.更新日付

  FROM G_食材廃棄F
  
  LEFT JOIN M_企業食材
	ON  G_食材廃棄F.企業CD = M_企業食材.企業CD 
	AND G_食材廃棄F.企業食材CD = M_企業食材.企業食材CD 

  LEFT JOIN M_廃棄理由
	ON  G_食材廃棄F.企業CD = M_廃棄理由.企業CD 
	AND G_食材廃棄F.廃棄区分 = M_廃棄理由.廃棄区分 
	AND G_食材廃棄F.廃棄理由CD = M_廃棄理由.廃棄理由CD 


GO







 