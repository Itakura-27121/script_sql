if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VM_配送店舗]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VM_配送店舗]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

--*************************************************************
--****** オブジェクト : ビュー VM_配送店舗
--****** 更新履歴 　　: 2001/02/13 新規作成 Shido.
--****** 更新履歴 　　: 2002/06/06 当日納品区分追加		みやぎ.
--****** 更新履歴 　　: 2003/11/05 レスポンス改善(旧バージョンに変更/マスタでデータを制御) 山村.
--*************************************************************

CREATE        VIEW VM_配送店舗

AS
SELECT
	M_企業仕入先.企業CD, M_店舗.店舗CD, M_企業仕入先.仕入先CD, M_企業仕入先.取引銀行CD, M_企業仕入先.取引銀行支店CD, 
	M_企業仕入先.預金種別, M_企業仕入先.口座番号, M_企業仕入先.口座名, M_企業仕入先.合計端数桁数, 
	M_企業仕入先.合計端数処理区分, M_企業仕入先.消費税区分, M_企業仕入先.消費税計算区分, 
	M_企業仕入先.消費税端数桁数, M_企業仕入先.消費税端数処理区分, M_企業仕入先.発注区分, 
	M_企業仕入先.支払通知書明細区分, M_企業仕入先.発注締時間
	,"納品日1" =
	CASE
		WHEN M_配送基本店舗通常.納品日1 IS NOT NULL THEN M_配送基本店舗通常.納品日1
		WHEN M_配送基本店舗通常.納品日1 IS NULL AND M_配送基本店舗当日.納品日1 IS NULL THEN 
			CASE WHEN M_配送基本地区通常.納品日1 IS NOT NULL THEN M_配送基本地区通常.納品日1 
				ELSE CASE WHEN M_配送基本地区通常.納品日1 IS NULL AND M_配送基本地区当日.納品日1 IS NULL THEN M_配送基本通常.納品日1 END END
	END
	,"納品日2" =
	CASE
		WHEN M_配送基本店舗通常.納品日2 IS NOT NULL THEN M_配送基本店舗通常.納品日2
		WHEN M_配送基本店舗通常.納品日2 IS NULL AND M_配送基本店舗当日.納品日2 IS NULL THEN 
			CASE WHEN M_配送基本地区通常.納品日2 IS NOT NULL THEN M_配送基本地区通常.納品日2 
				ELSE CASE WHEN M_配送基本地区通常.納品日2 IS NULL AND M_配送基本地区当日.納品日2 IS NULL THEN M_配送基本通常.納品日2 END END
	END
	,"納品日3" =
	CASE
		WHEN M_配送基本店舗通常.納品日3 IS NOT NULL THEN M_配送基本店舗通常.納品日3
		WHEN M_配送基本店舗通常.納品日3 IS NULL AND M_配送基本店舗当日.納品日3 IS NULL THEN 
			CASE WHEN M_配送基本地区通常.納品日3 IS NOT NULL THEN M_配送基本地区通常.納品日3 
				ELSE CASE WHEN M_配送基本地区通常.納品日3 IS NULL AND M_配送基本地区当日.納品日3 IS NULL THEN M_配送基本通常.納品日3 END END
	END

	,"納品日4" =
	CASE
		WHEN M_配送基本店舗通常.納品日4 IS NOT NULL THEN M_配送基本店舗通常.納品日4
		WHEN M_配送基本店舗通常.納品日4 IS NULL AND M_配送基本店舗当日.納品日4 IS NULL THEN 
			CASE WHEN M_配送基本地区通常.納品日4 IS NOT NULL THEN M_配送基本地区通常.納品日4 
				ELSE CASE WHEN M_配送基本地区通常.納品日4 IS NULL AND M_配送基本地区当日.納品日4 IS NULL THEN M_配送基本通常.納品日4 END END
	END

	,"納品日5" =
	CASE
		WHEN M_配送基本店舗通常.納品日5 IS NOT NULL THEN M_配送基本店舗通常.納品日5
		WHEN M_配送基本店舗通常.納品日5 IS NULL AND M_配送基本店舗当日.納品日5 IS NULL THEN 
			CASE WHEN M_配送基本地区通常.納品日5 IS NOT NULL THEN M_配送基本地区通常.納品日5 
				ELSE CASE WHEN M_配送基本地区通常.納品日5 IS NULL AND M_配送基本地区当日.納品日5 IS NULL THEN M_配送基本通常.納品日5 END END
	END

	,"納品日6" =
	CASE
		WHEN M_配送基本店舗通常.納品日6 IS NOT NULL THEN M_配送基本店舗通常.納品日6
		WHEN M_配送基本店舗通常.納品日6 IS NULL AND M_配送基本店舗当日.納品日6 IS NULL THEN 
			CASE WHEN M_配送基本地区通常.納品日6 IS NOT NULL THEN M_配送基本地区通常.納品日6 
				ELSE CASE WHEN M_配送基本地区通常.納品日6 IS NULL AND M_配送基本地区当日.納品日6 IS NULL THEN M_配送基本通常.納品日6 END END
	END

	,"納品日7" =
	CASE
		WHEN M_配送基本店舗通常.納品日7 IS NOT NULL THEN M_配送基本店舗通常.納品日7
		WHEN M_配送基本店舗通常.納品日7 IS NULL AND M_配送基本店舗当日.納品日7 IS NULL THEN 
			CASE WHEN M_配送基本地区通常.納品日7 IS NOT NULL THEN M_配送基本地区通常.納品日7 
				ELSE CASE WHEN M_配送基本地区通常.納品日7 IS NULL AND M_配送基本地区当日.納品日7 IS NULL THEN M_配送基本通常.納品日7 END END
	END

	,"当日納品日1" =
	CASE
		WHEN M_配送基本店舗当日.納品日1 IS NOT NULL THEN M_配送基本店舗当日.納品日1
		WHEN M_配送基本店舗当日.納品日1 IS NULL AND M_配送基本店舗通常.納品日1 IS NULL THEN 
			CASE WHEN M_配送基本地区当日.納品日1 IS NOT NULL THEN M_配送基本地区当日.納品日1 
				ELSE CASE WHEN M_配送基本地区当日.納品日1 IS NULL AND M_配送基本地区通常.納品日1 IS NULL THEN M_配送基本当日.納品日1 END END
	END
	,"当日納品日2" =
	CASE
		WHEN M_配送基本店舗当日.納品日2 IS NOT NULL THEN M_配送基本店舗当日.納品日2
		WHEN M_配送基本店舗当日.納品日2 IS NULL AND M_配送基本店舗通常.納品日2 IS NULL THEN 
			CASE WHEN M_配送基本地区当日.納品日2 IS NOT NULL THEN M_配送基本地区当日.納品日2 
				ELSE CASE WHEN M_配送基本地区当日.納品日2 IS NULL AND M_配送基本地区通常.納品日2 IS NULL THEN M_配送基本当日.納品日2 END END
	END
	,"当日納品日3" =
	CASE
		WHEN M_配送基本店舗当日.納品日3 IS NOT NULL THEN M_配送基本店舗当日.納品日3
		WHEN M_配送基本店舗当日.納品日3 IS NULL AND M_配送基本店舗通常.納品日3 IS NULL THEN 
			CASE WHEN M_配送基本地区当日.納品日3 IS NOT NULL THEN M_配送基本地区当日.納品日3 
				ELSE CASE WHEN M_配送基本地区当日.納品日3 IS NULL AND M_配送基本地区通常.納品日3 IS NULL THEN M_配送基本当日.納品日3 END END
	END

	,"当日納品日4" =
	CASE
		WHEN M_配送基本店舗当日.納品日4 IS NOT NULL THEN M_配送基本店舗当日.納品日4
		WHEN M_配送基本店舗当日.納品日4 IS NULL AND M_配送基本店舗通常.納品日4 IS NULL THEN 
			CASE WHEN M_配送基本地区当日.納品日4 IS NOT NULL THEN M_配送基本地区当日.納品日4 
				ELSE CASE WHEN M_配送基本地区当日.納品日4 IS NULL AND M_配送基本地区通常.納品日4 IS NULL THEN M_配送基本当日.納品日4 END END
	END

	,"当日納品日5" =
	CASE
		WHEN M_配送基本店舗当日.納品日5 IS NOT NULL THEN M_配送基本店舗当日.納品日5
		WHEN M_配送基本店舗当日.納品日5 IS NULL AND M_配送基本店舗通常.納品日5 IS NULL THEN 
			CASE WHEN M_配送基本地区当日.納品日5 IS NOT NULL THEN M_配送基本地区当日.納品日5 
				ELSE CASE WHEN M_配送基本地区当日.納品日5 IS NULL AND M_配送基本地区通常.納品日5 IS NULL THEN M_配送基本当日.納品日5 END END
	END

	,"当日納品日6" =
	CASE
		WHEN M_配送基本店舗当日.納品日6 IS NOT NULL THEN M_配送基本店舗当日.納品日6
		WHEN M_配送基本店舗当日.納品日6 IS NULL AND M_配送基本店舗通常.納品日6 IS NULL THEN 
			CASE WHEN M_配送基本地区当日.納品日6 IS NOT NULL THEN M_配送基本地区当日.納品日6 
				ELSE CASE WHEN M_配送基本地区当日.納品日6 IS NULL AND M_配送基本地区通常.納品日6 IS NULL THEN M_配送基本当日.納品日6 END END
	END

	,"当日納品日7" =
	CASE
		WHEN M_配送基本店舗当日.納品日7 IS NOT NULL THEN M_配送基本店舗当日.納品日7
		WHEN M_配送基本店舗当日.納品日7 IS NULL AND M_配送基本店舗通常.納品日7 IS NULL THEN 
			CASE WHEN M_配送基本地区当日.納品日7 IS NOT NULL THEN M_配送基本地区当日.納品日7 
				ELSE CASE WHEN M_配送基本地区当日.納品日7 IS NULL AND M_配送基本地区通常.納品日7 IS NULL THEN M_配送基本当日.納品日7 END END
	END
FROM 
	(M_企業仕入先 INNER JOIN M_店舗 ON M_企業仕入先.企業CD = M_店舗.企業CD)
	LEFT JOIN (SELECT * FROM M_配送基本 WHERE M_配送基本.当日納品区分 = 0)  as M_配送基本通常 ON (M_店舗.企業CD = M_配送基本通常.企業CD) AND (M_企業仕入先.仕入先CD = M_配送基本通常.仕入先CD)
	LEFT JOIN (SELECT M_配送基本地区.*,M_仕入先営業所設定.店舗CD FROM M_配送基本地区 INNER JOIN M_仕入先営業所設定 ON M_配送基本地区.企業CD = M_仕入先営業所設定.企業CD AND M_配送基本地区.仕入先CD = M_仕入先営業所設定.仕入先CD AND M_配送基本地区.地区CD = M_仕入先営業所設定.営業所CD WHERE M_配送基本地区.当日納品区分 =0) as M_配送基本地区通常 ON (M_店舗.企業CD = M_配送基本地区通常.企業CD) AND (M_店舗.店舗CD = M_配送基本地区通常.店舗CD) AND (M_企業仕入先.仕入先CD = M_配送基本地区通常.仕入先CD)
	LEFT JOIN (SELECT * FROM M_配送基本店舗 WHERE M_配送基本店舗.当日納品区分 = 0) as M_配送基本店舗通常 ON (M_店舗.企業CD = M_配送基本店舗通常.企業CD) AND (M_店舗.店舗CD = M_配送基本店舗通常.店舗CD) AND (M_企業仕入先.仕入先CD = M_配送基本店舗通常.仕入先CD) 
	LEFT JOIN (SELECT * FROM M_配送基本 WHERE M_配送基本.当日納品区分 = 1) as M_配送基本当日 ON (M_店舗.企業CD = M_配送基本当日.企業CD) AND (M_企業仕入先.仕入先CD = M_配送基本当日.仕入先CD)
	LEFT JOIN (SELECT M_配送基本地区.*,M_仕入先営業所設定.店舗CD FROM M_配送基本地区 INNER JOIN M_仕入先営業所設定 ON M_配送基本地区.企業CD = M_仕入先営業所設定.企業CD AND M_配送基本地区.仕入先CD = M_仕入先営業所設定.仕入先CD AND M_配送基本地区.地区CD = M_仕入先営業所設定.営業所CD WHERE M_配送基本地区.当日納品区分 = 1)  as M_配送基本地区当日 ON (M_店舗.企業CD = M_配送基本地区当日.企業CD) AND (M_店舗.店舗CD = M_配送基本地区当日.店舗CD) AND (M_企業仕入先.仕入先CD = M_配送基本地区当日.仕入先CD)
	LEFT JOIN (SELECT * FROM M_配送基本店舗 WHERE M_配送基本店舗.当日納品区分 = 1) as M_配送基本店舗当日 ON (M_店舗.企業CD = M_配送基本店舗当日.企業CD) AND (M_店舗.店舗CD = M_配送基本店舗当日.店舗CD) AND (M_企業仕入先.仕入先CD = M_配送基本店舗当日.仕入先CD)



GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

