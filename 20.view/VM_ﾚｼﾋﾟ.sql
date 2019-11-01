--*************************************************************
--****** オブジェクト : View [VM_ﾚｼﾋﾟ]
--****** 更新履歴     : 2010/02/23 Rev 10.2.23 新規作成 by M.Iiduka
--******
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_ﾚｼﾋﾟ') and sysstat & 0xf = 2)
	drop view VM_ﾚｼﾋﾟ
GO

CREATE VIEW VM_ﾚｼﾋﾟ

AS

SELECT DISTINCT
	   M_ﾚｼﾋﾟ.企業CD
      ,M_ﾚｼﾋﾟ.業態CD
      ,M_ﾚｼﾋﾟ.ﾒﾆｭｰ区分
      ,M_ﾚｼﾋﾟ.ﾒﾆｭｰCD
      ,CASE WHEN ﾒﾆｭｰ区分=0 THEN --ﾒﾆｭｰ区分=1 ⇒ 半製品
       		CASE WHEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD IS NULL
       		THEN --店舗ﾒﾆｭｰ無し
       			CASE WHEN M_ﾒﾆｭｰ.新予約日 > CONVERT(VARCHAR(10),GETDATE(),111) 
       			THEN M_ﾒﾆｭｰ.ﾒﾆｭｰ名称
       			ELSE M_ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END
       		ELSE --店舗ﾒﾆｭｰ有り
       			CASE WHEN M_店舗ﾒﾆｭｰ.新予約日 > CONVERT(VARCHAR(10),GETDATE(),111) 
       			THEN M_店舗ﾒﾆｭｰ.ﾒﾆｭｰ名称
       			ELSE M_店舗ﾒﾆｭｰ.新ﾒﾆｭｰ名称 END
       		END
       ELSE NULL END ﾒﾆｭｰ名称
      ,M_ﾚｼﾋﾟ.新旧区分
      ,M_ﾚｼﾋﾟ.ﾚｼﾋﾟ区分
      ,M_ﾚｼﾋﾟ.ｻﾌﾞﾒﾆｭｰCD
      ,M_ﾚｼﾋﾟ.基本食材CD
      ,M_ﾚｼﾋﾟ.食材CD
      ,M_企業食材.企業食材名称 AS 食材名称
      ,M_ﾚｼﾋﾟ.発注制御区分
      ,M_ﾚｼﾋﾟ.使用数量
      ,M_ﾚｼﾋﾟ.売価
      ,M_ﾚｼﾋﾟ.ﾕｰｻﾞID
      ,M_ﾚｼﾋﾟ.更新日付
FROM M_ﾚｼﾋﾟ
LEFT JOIN M_企業食材
ON M_ﾚｼﾋﾟ.企業CD=M_企業食材.企業CD
AND M_ﾚｼﾋﾟ.食材CD=M_企業食材.企業食材CD
LEFT JOIN M_ﾒﾆｭｰ
ON M_ﾚｼﾋﾟ.企業CD=M_ﾒﾆｭｰ.企業CD
AND M_ﾚｼﾋﾟ.業態CD=M_ﾒﾆｭｰ.業態CD
AND M_ﾚｼﾋﾟ.ﾒﾆｭｰCD=M_ﾒﾆｭｰ.ﾒﾆｭｰCDX
LEFT JOIN M_店舗ﾒﾆｭｰ
ON M_ﾚｼﾋﾟ.企業CD=M_店舗ﾒﾆｭｰ.企業CD
AND M_ﾚｼﾋﾟ.業態CD=M_店舗ﾒﾆｭｰ.業態CD
AND M_ﾚｼﾋﾟ.ﾒﾆｭｰCD=CONVERT(VARCHAR(8),M_店舗ﾒﾆｭｰ.ﾒﾆｭｰCD)

GO
