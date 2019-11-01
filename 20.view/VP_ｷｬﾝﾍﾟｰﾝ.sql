--*************************************************************
--****** オブジェクト : View [VP_ｷｬﾝﾍﾟｰﾝ]
--****** 更新履歴 　　: 2007/10/02 新規作成 By 大庭
--****** 更新履歴 　　: 2009/06/17 [分類CD]、[ｷｬﾝﾍﾟｰﾝﾒﾆｭｰ名称]追加 by 大庭
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VP_ｷｬﾝﾍﾟｰﾝ') and sysstat & 0xf = 2)
	drop view VP_ｷｬﾝﾍﾟｰﾝ
GO



CREATE VIEW VP_ｷｬﾝﾍﾟｰﾝ

AS

SELECT
	M_宅配ｼｽﾃﾑ管理.企業CD,
	M_宅配ｼｽﾃﾑ管理.店舗CD,
	M_ｷｬﾝﾍﾟｰﾝ.ﾁﾗｼ識別番号,
	M_ｷｬﾝﾍﾟｰﾝ.販促区分 分類CD,
	M_ｷｬﾝﾍﾟｰﾝ.ﾒﾆｭｰCD,
	case when isnull(M_ｷｬﾝﾍﾟｰﾝ.ﾒﾆｭｰ名称,'')<>'' 
		then M_ｷｬﾝﾍﾟｰﾝ.ﾒﾆｭｰ名称 
		else M_ﾒﾆｭｰ詳細.ﾒﾆｭｰ名称
	end as ｷｬﾝﾍﾟｰﾝﾒﾆｭｰ名称,
	M_ｷｬﾝﾍﾟｰﾝ.設定CD1,
	M_ｷｬﾝﾍﾟｰﾝ.設定CD2,
	M_ｷｬﾝﾍﾟｰﾝ.ｷｬﾝﾍﾟｰﾝ価格
	
FROM M_宅配ｼｽﾃﾑ管理

LEFT JOIN M_店舗
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_店舗.企業CD 
	AND M_宅配ｼｽﾃﾑ管理.店舗CD = M_店舗.店舗CD
	
INNER JOIN M_ｷｬﾝﾍﾟｰﾝ
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_ｷｬﾝﾍﾟｰﾝ.企業CD 
	AND M_店舗.業態CD = M_ｷｬﾝﾍﾟｰﾝ.業態CD
	AND M_ｷｬﾝﾍﾟｰﾝ.店舗CD=0

LEFT JOIN M_販促ﾁﾗｼ
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_販促ﾁﾗｼ.企業CD 
	AND M_ｷｬﾝﾍﾟｰﾝ.ﾁﾗｼ識別番号 = M_販促ﾁﾗｼ.ﾁﾗｼ識別番号
	AND M_販促ﾁﾗｼ.販促終了 >=  convert(varchar,getdate(),111)
	
LEFT JOIN M_ﾒﾆｭｰ詳細
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_ﾒﾆｭｰ詳細.企業CD 
	AND M_店舗.業態CD = M_ﾒﾆｭｰ詳細.業態CD
	AND M_ｷｬﾝﾍﾟｰﾝ.ﾒﾆｭｰCD = M_ﾒﾆｭｰ詳細.ﾒﾆｭｰCD
	
LEFT JOIN M_店舗未使用ﾒﾆｭｰ
	ON 	M_宅配ｼｽﾃﾑ管理.企業CD = M_店舗未使用ﾒﾆｭｰ.企業CD 
	AND M_宅配ｼｽﾃﾑ管理.店舗CD = M_店舗未使用ﾒﾆｭｰ.店舗CD
	AND M_ｷｬﾝﾍﾟｰﾝ.ﾒﾆｭｰCD = M_店舗未使用ﾒﾆｭｰ.ﾒﾆｭｰCD

LEFT JOIN(
		SELECT 企業CD,店舗CD,ﾁﾗｼ識別番号,設定CD1,設定CD2 
		FROM M_ｷｬﾝﾍﾟｰﾝ 
		WHERE 業態CD=0 
		GROUP BY 企業CD,店舗CD,ﾁﾗｼ識別番号,設定CD1,設定CD2)AS 店舗ｷｬﾝﾍﾟｰﾝ
	ON  M_ｷｬﾝﾍﾟｰﾝ.企業CD = 店舗ｷｬﾝﾍﾟｰﾝ.企業CD 
	AND M_宅配ｼｽﾃﾑ管理.店舗CD = 店舗ｷｬﾝﾍﾟｰﾝ.店舗CD
	AND M_ｷｬﾝﾍﾟｰﾝ.ﾁﾗｼ識別番号 = 店舗ｷｬﾝﾍﾟｰﾝ.ﾁﾗｼ識別番号
	AND M_ｷｬﾝﾍﾟｰﾝ.設定CD1 = 店舗ｷｬﾝﾍﾟｰﾝ.設定CD1
	AND M_ｷｬﾝﾍﾟｰﾝ.設定CD2 = 店舗ｷｬﾝﾍﾟｰﾝ.設定CD2
	
WHERE  M_店舗未使用ﾒﾆｭｰ.ﾒﾆｭｰCD is Null
and 店舗ｷｬﾝﾍﾟｰﾝ.企業CD is null

	
UNION

SELECT
	M_宅配ｼｽﾃﾑ管理.企業CD,
	M_宅配ｼｽﾃﾑ管理.店舗CD,
	M_ｷｬﾝﾍﾟｰﾝ.ﾁﾗｼ識別番号,
	M_ｷｬﾝﾍﾟｰﾝ.販促区分 分類CD,
	M_ｷｬﾝﾍﾟｰﾝ.ﾒﾆｭｰCD,
	case when isnull(M_ｷｬﾝﾍﾟｰﾝ.ﾒﾆｭｰ名称,'')<>'' 
		then M_ｷｬﾝﾍﾟｰﾝ.ﾒﾆｭｰ名称 
		else M_ﾒﾆｭｰ詳細.ﾒﾆｭｰ名称
	end as ﾒﾆｭｰ名称,	
	M_ｷｬﾝﾍﾟｰﾝ.設定CD1,
	M_ｷｬﾝﾍﾟｰﾝ.設定CD2,
	M_ｷｬﾝﾍﾟｰﾝ.ｷｬﾝﾍﾟｰﾝ価格
	
FROM M_宅配ｼｽﾃﾑ管理

LEFT JOIN M_店舗
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_店舗.企業CD 
	AND M_宅配ｼｽﾃﾑ管理.店舗CD = M_店舗.店舗CD

INNER JOIN M_ｷｬﾝﾍﾟｰﾝ
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_ｷｬﾝﾍﾟｰﾝ.企業CD 
	AND M_宅配ｼｽﾃﾑ管理.店舗CD = M_ｷｬﾝﾍﾟｰﾝ.店舗CD
	AND M_ｷｬﾝﾍﾟｰﾝ.業態CD=0

LEFT JOIN M_販促ﾁﾗｼ
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_販促ﾁﾗｼ.企業CD 
	AND M_ｷｬﾝﾍﾟｰﾝ.ﾁﾗｼ識別番号 = M_販促ﾁﾗｼ.ﾁﾗｼ識別番号
	AND M_販促ﾁﾗｼ.販促終了 >=  convert(varchar,getdate(),111)
	
LEFT JOIN M_店舗未使用ﾒﾆｭｰ
	ON 	M_宅配ｼｽﾃﾑ管理.企業CD = M_店舗未使用ﾒﾆｭｰ.企業CD 
	AND M_宅配ｼｽﾃﾑ管理.店舗CD = M_店舗未使用ﾒﾆｭｰ.店舗CD
	AND M_ｷｬﾝﾍﾟｰﾝ.ﾒﾆｭｰCD = M_店舗未使用ﾒﾆｭｰ.ﾒﾆｭｰCD

LEFT JOIN M_ﾒﾆｭｰ詳細
	ON  M_宅配ｼｽﾃﾑ管理.企業CD = M_ﾒﾆｭｰ詳細.企業CD 
	AND M_店舗.業態CD = M_ﾒﾆｭｰ詳細.業態CD
	AND M_ｷｬﾝﾍﾟｰﾝ.ﾒﾆｭｰCD = M_ﾒﾆｭｰ詳細.ﾒﾆｭｰCD	

WHERE  M_店舗未使用ﾒﾆｭｰ.ﾒﾆｭｰCD is Null

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO




