--*************************************************************
--****** オブジェクト : View [VG_食材廃棄DL_IVY]
--****** 更新履歴 　　: 2013/09/08 新規作成 By yamamura
--****** 更新履歴 　　: 2014/04/30 理由の取得部バグ修正 By yamamura
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VG_食材廃棄DL_IVY') and sysstat & 0xf = 2)
	drop view VG_食材廃棄DL_IVY
GO

CREATE VIEW VG_食材廃棄DL_IVY

AS

SELECT ID
      ,G_食材廃棄F.企業CD
      ,G_食材廃棄F.店舗CD
      ,部門CD
      ,廃棄日
      ,G_食材廃棄F.廃棄区分
      ,ﾒﾆｭｰ区分
      ,G_食材廃棄F.ﾒﾆｭｰCD
	  ,M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称
      ,G_食材廃棄F.企業食材CD
      ,M_企業食材.企業食材名称
      ,G_食材廃棄F.廃棄理由CD
      ,CASE WHEN G_食材廃棄F.ﾒﾆｭｰ区分=0 THEN M_廃棄理由_ﾒﾆｭｰ.廃棄理由名称 ELSE M_廃棄理由_食材.廃棄理由名称 END 廃棄理由名称
      ,廃棄数量
      ,廃棄金額
      ,廃棄単価
      ,G_食材廃棄F.ﾕｰｻﾞID
      ,G_食材廃棄F.更新日付

  FROM G_食材廃棄F
  
  LEFT JOIN M_企業食材
	ON  G_食材廃棄F.企業CD = M_企業食材.企業CD 
	AND G_食材廃棄F.企業食材CD = M_企業食材.企業食材CD 

  LEFT JOIN (SELECT * FROM M_廃棄理由 WHERE 廃棄区分=1) M_廃棄理由_食材
	ON  G_食材廃棄F.企業CD = M_廃棄理由_食材.企業CD 
	AND G_食材廃棄F.廃棄理由CD = M_廃棄理由_食材.廃棄理由CD 
	AND G_食材廃棄F.ﾒﾆｭｰ区分 <> 0 

  LEFT JOIN (SELECT * FROM M_廃棄理由 WHERE 廃棄区分=0) M_廃棄理由_ﾒﾆｭｰ
	ON  G_食材廃棄F.企業CD = M_廃棄理由_ﾒﾆｭｰ.企業CD 
	AND G_食材廃棄F.廃棄理由CD = M_廃棄理由_ﾒﾆｭｰ.廃棄理由CD 
	AND G_食材廃棄F.ﾒﾆｭｰ区分 = 0 

  LEFT JOIN M_店舗ﾒﾆｭｰ
	ON  G_食材廃棄F.企業CD = M_店舗ﾒﾆｭｰ.企業CD 
	AND G_食材廃棄F.店舗CD = M_店舗ﾒﾆｭｰ.店舗CD 
	AND G_食材廃棄F.ﾒﾆｭｰCD = M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD 
	AND G_食材廃棄F.ﾒﾆｭｰ区分 = 0 


GO







 