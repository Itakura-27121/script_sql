if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_連絡票出力]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_連絡票出力]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PM_連絡票出力
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PM_連絡票出力
 *	機能概要	: 連絡票(Excel)の出力で使用するプロシージャ
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *	戻値		: 成否
 *	備考		: 
 *	更新履歴	: Rev 12.10.26 No.12_008 国分(見積作成支援) 新規作成 by 吉村
 *	            : Rev 12.12.14 賞味期限→賞味期間 by 吉村
 *	            : Rev 13.1.10  支社登録の値を判定で求めるように修正 by 吉村
 ************************************************************************/

	SELECT
		 [SVUR_K見積書].[見積書番号] AS [シート名]
		,[SVUR_K見積書].[見積書番号] AS [見積ＮＯ]
		,[UR_K見積書HF].[見積者住所２] AS [部署名]
		,CAST([UR_K見積書HF].[得意先コード] AS VARCHAR) + ' ' + [UR_K見積書HF].[得意先表示名] AS [得意先(量販店）]
		,REPLACE(RIGHT(CONVERT(VARCHAR, GETDATE(), 111), 5), '/', '月') + '日' AS [発信日付]
		,[UR_K見積書HF].[摘要] AS [摘要]
		,[SVUR_K見積書].[行番号]
		,CASE WHEN EXISTS
		 (SELECT * FROM [UM_K商品マスタ会計単位別属性部]
		  WHERE [UM_K商品マスタ会計単位別属性部].[仕入先CD] = [UR_K見積書HF].[仕入先CD]
		    AND [UM_K商品マスタ会計単位別属性部].[国分商品コード] = [UR_K見積書MF].[国分商品コード]
		    AND [UM_K商品マスタ会計単位別属性部].[会計単位] = [UR_K見積書HF].[会計単位]
		 )
		 THEN '有'
		 ELSE
		 (CASE WHEN EXISTS
		  (SELECT * FROM [UM_K商品マスタ基本属性部]
		   WHERE [UM_K商品マスタ基本属性部].[仕入先CD] = [UR_K見積書HF].[仕入先CD]
		     AND [UM_K商品マスタ基本属性部].[国分商品コード] = [UR_K見積書MF].[国分商品コード]
		  )
		  THEN '未'
		  ELSE '無'
		  END)
		 END AS [支社登録]
		,ISNULL([UR_K見積書MF].[見積先商品コード],'') AS [先方コード]
		,ISNULL([UR_K見積書MF].[見積先商品コード],'') AS [伝票用先方コード]
		,ISNULL([UR_K見積書MF].[JANコード],'') AS [JANコード]
		,[UR_K見積書MF].[国分商品コード] AS [KKコード]
		,[UR_K見積書MF].[メーカー表示名称] AS [メーカー名]
		,[UR_K見積書MF].[仕入先表示名称] AS [仕入先名]
		,[SVUR_K見積書].[商品名] AS [商品名]
		,[SVUR_K見積書].[規格] AS [規格]
		,[SVUR_K見積書].[入数] AS [入数]
		,[SVUR_K見積書].[単位名] AS [単位]
		,[UR_K見積書MF].[生販単価] AS [生販単価]
		,CASE WHEN [UR_K見積書MF].[仕入割戻区分] = 2
		 THEN [UR_K見積書MF].[仕入割戻]
		 ELSE [UR_K見積書MF].[生販単価] * [UR_K見積書MF].[仕入割戻] / 100
		 END AS [仕入割戻＜額＞]
		,CASE WHEN [UR_K見積書MF].[仕入割戻区分] = 2
		 THEN [UR_K見積書MF].[仕入割戻] * 100 / [UR_K見積書MF].[生販単価]
		 ELSE [UR_K見積書MF].[仕入割戻]
		 END AS [仕入割戻＜率＞]
		,CASE WHEN [UR_K見積書MF].[仕入条件１区分] = 2
		 THEN [UR_K見積書MF].[仕入条件１]
		 ELSE [UR_K見積書MF].[生販単価] * [UR_K見積書MF].[仕入条件１] / 100
		 END AS [仕入条件１＜額＞]
		,CASE WHEN [UR_K見積書MF].[仕入条件１区分] = 2
		 THEN [UR_K見積書MF].[仕入条件１] * 100 / [UR_K見積書MF].[生販単価]
		 ELSE [UR_K見積書MF].[仕入条件１]
		 END AS [仕入条件１＜率＞]
		,CASE WHEN [UR_K見積書MF].[仕入条件２区分] = 2
		 THEN [UR_K見積書MF].[仕入条件２]
		 ELSE [UR_K見積書MF].[生販単価] * [UR_K見積書MF].[仕入条件２] / 100
		 END AS [仕入条件２＜額＞]
		,CASE WHEN [UR_K見積書MF].[仕入条件２区分] = 2
		 THEN [UR_K見積書MF].[仕入条件２] * 100 / [UR_K見積書MF].[生販単価]
		 ELSE [UR_K見積書MF].[仕入条件２]
		 END AS [仕入条件２＜率＞]
		,CASE WHEN [UR_K見積書MF].[約定条件１区分] = 2
		 THEN [UR_K見積書MF].[約定条件１]
		 ELSE [UR_K見積書MF].[納価] * [UR_K見積書MF].[約定条件１] / 100
		 END AS [約定条件１＜額＞]
		,CASE WHEN [UR_K見積書MF].[約定条件１区分] = 2
		 THEN [UR_K見積書MF].[約定条件１] * 100 / [UR_K見積書MF].[納価]
		 ELSE [UR_K見積書MF].[約定条件１]
		 END AS [約定条件１＜率＞]
		,CASE WHEN [UR_K見積書MF].[約定条件２区分] = 2
		 THEN [UR_K見積書MF].[約定条件２]
		 ELSE [UR_K見積書MF].[納価] * [UR_K見積書MF].[約定条件２] / 100
		 END AS [約定条件２＜額＞]
		,CASE WHEN [UR_K見積書MF].[約定条件２区分] = 2
		 THEN [UR_K見積書MF].[約定条件２] * 100 / [UR_K見積書MF].[納価]
		 ELSE [UR_K見積書MF].[約定条件２]
		 END AS [約定条件２＜率＞]
		,[UR_K見積書MF].[納価] AS [納価]
		,CASE WHEN [UR_K見積書MF].[売上割戻区分] = 2
		 THEN [UR_K見積書MF].[売上割戻]
		 ELSE [UR_K見積書MF].[納価] * [UR_K見積書MF].[売上割戻] / 100
		 END AS [売上割戻＜額＞]
		,CASE WHEN [UR_K見積書MF].[売上割戻区分] = 2
		 THEN [UR_K見積書MF].[売上割戻] * 100 / [UR_K見積書MF].[納価]
		 ELSE [UR_K見積書MF].[売上割戻]
		 END AS [売上割戻＜率＞]
		,CASE WHEN ([UR_K見積書MF].[生販単価] IS NULL OR [UR_K見積書MF].[納価] IS NULL)
		 THEN NULL
		 ELSE
		 (([UR_K見積書MF].[納価]
		 - (CASE WHEN [UR_K見積書MF].[売上割戻区分] = 2 THEN ISNULL([UR_K見積書MF].[売上割戻], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[売上割戻] / 100, 0) END))
		 - ([UR_K見積書MF].[生販単価]
		 - (CASE WHEN [UR_K見積書MF].[仕入割戻区分] = 2 THEN ISNULL([UR_K見積書MF].[仕入割戻], 0) ELSE ISNULL([UR_K見積書MF].[生販単価] * [UR_K見積書MF].[仕入割戻] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[仕入条件１区分] = 2 THEN ISNULL([UR_K見積書MF].[仕入条件１], 0) ELSE ISNULL([UR_K見積書MF].[生販単価] * [UR_K見積書MF].[仕入条件１] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[仕入条件２区分] = 2 THEN ISNULL([UR_K見積書MF].[仕入条件２], 0) ELSE ISNULL([UR_K見積書MF].[生販単価] * [UR_K見積書MF].[仕入条件２] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[約定条件１区分] = 2 THEN ISNULL([UR_K見積書MF].[約定条件１], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[約定条件１] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[約定条件２区分] = 2 THEN ISNULL([UR_K見積書MF].[約定条件２], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[約定条件２] / 100, 0) END)))
		 END AS [売上総利益＜額＞]
		,CASE WHEN ([UR_K見積書MF].[生販単価] IS NULL OR ISNULL([UR_K見積書MF].[納価], 0) = 0)
		 THEN NULL
		 ELSE
		 (([UR_K見積書MF].[納価]
		 - (CASE WHEN [UR_K見積書MF].[売上割戻区分] = 2 THEN ISNULL([UR_K見積書MF].[売上割戻], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[売上割戻] / 100, 0) END))
		 - ([UR_K見積書MF].[生販単価]
		 - (CASE WHEN [UR_K見積書MF].[仕入割戻区分] = 2 THEN ISNULL([UR_K見積書MF].[仕入割戻], 0) ELSE ISNULL([UR_K見積書MF].[生販単価] * [UR_K見積書MF].[仕入割戻] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[仕入条件１区分] = 2 THEN ISNULL([UR_K見積書MF].[仕入条件１], 0) ELSE ISNULL([UR_K見積書MF].[生販単価] * [UR_K見積書MF].[仕入条件１] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[仕入条件２区分] = 2 THEN ISNULL([UR_K見積書MF].[仕入条件２], 0) ELSE ISNULL([UR_K見積書MF].[生販単価] * [UR_K見積書MF].[仕入条件２] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[約定条件１区分] = 2 THEN ISNULL([UR_K見積書MF].[約定条件１], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[約定条件１] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[約定条件２区分] = 2 THEN ISNULL([UR_K見積書MF].[約定条件２], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[約定条件２] / 100, 0) END))) * 100 / [UR_K見積書MF].[納価]
		 END AS [売上総利益＜率＞]
		,CASE WHEN [UR_K見積書MF].[役務収益区分] = 2
		 THEN [UR_K見積書MF].[役務収益]
		 ELSE [UR_K見積書MF].[納価] * [UR_K見積書MF].[役務収益] / 100
		 END AS [役務収益＜額＞]
		,CASE WHEN [UR_K見積書MF].[役務収益区分] = 2
		 THEN [UR_K見積書MF].[役務収益] * 100 / [UR_K見積書MF].[納価]
		 ELSE [UR_K見積書MF].[役務収益]
		 END AS [役務収益＜率＞]
		,CASE WHEN [UR_K見積書MF].[物流費区分] = 2
		 THEN [UR_K見積書MF].[物流費]
		 ELSE [UR_K見積書MF].[納価] * [UR_K見積書MF].[物流費] / 100
		 END AS [物流費＜額＞]
		,CASE WHEN [UR_K見積書MF].[物流費区分] = 2
		 THEN [UR_K見積書MF].[物流費] * 100 / [UR_K見積書MF].[納価]
		 ELSE [UR_K見積書MF].[物流費]
		 END AS [物流費＜率＞]
		,CASE WHEN ([UR_K見積書MF].[生販単価] IS NULL OR [UR_K見積書MF].[納価] IS NULL)
		 THEN NULL
		 ELSE
		 ((([UR_K見積書MF].[納価]
		 - (CASE WHEN [売上割戻区分] = 2 THEN ISNULL([UR_K見積書MF].[売上割戻], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[売上割戻] / 100, 0) END))
		 - ([UR_K見積書MF].[生販単価]
		 - (CASE WHEN [UR_K見積書MF].[仕入割戻区分] = 2 THEN ISNULL([UR_K見積書MF].[仕入割戻], 0) ELSE ISNULL([UR_K見積書MF].[生販単価] * [UR_K見積書MF].[仕入割戻] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[仕入条件１区分] = 2 THEN ISNULL([UR_K見積書MF].[仕入条件１], 0) ELSE ISNULL([UR_K見積書MF].[生販単価] * [UR_K見積書MF].[仕入条件１] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[仕入条件２区分] = 2 THEN ISNULL([UR_K見積書MF].[仕入条件２], 0) ELSE ISNULL([UR_K見積書MF].[生販単価] * [UR_K見積書MF].[仕入条件２] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[約定条件１区分] = 2 THEN ISNULL([UR_K見積書MF].[約定条件１], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[約定条件１] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[約定条件２区分] = 2 THEN ISNULL([UR_K見積書MF].[約定条件２], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[約定条件２] / 100, 0) END)))
		 + (CASE WHEN [UR_K見積書MF].[役務収益区分] = 2 THEN ISNULL([UR_K見積書MF].[役務収益], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[役務収益] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[物流費区分] = 2 THEN ISNULL([UR_K見積書MF].[物流費], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[物流費] / 100, 0) END))
		 END AS [限界利益＜額＞]
		,CASE WHEN ([UR_K見積書MF].[生販単価] IS NULL OR ISNULL([UR_K見積書MF].[納価], 0) = 0)
		 THEN NULL
		 ELSE
		 ((([UR_K見積書MF].[納価]
		 - (CASE WHEN [売上割戻区分] = 2 THEN ISNULL([UR_K見積書MF].[売上割戻], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[売上割戻] / 100, 0) END))
		 - ([UR_K見積書MF].[生販単価]
		 - (CASE WHEN [UR_K見積書MF].[仕入割戻区分] = 2 THEN ISNULL([UR_K見積書MF].[仕入割戻], 0) ELSE ISNULL([UR_K見積書MF].[生販単価] * [UR_K見積書MF].[仕入割戻] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[仕入条件１区分] = 2 THEN ISNULL([UR_K見積書MF].[仕入条件１], 0) ELSE ISNULL([UR_K見積書MF].[生販単価] * [UR_K見積書MF].[仕入条件１] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[仕入条件２区分] = 2 THEN ISNULL([UR_K見積書MF].[仕入条件２], 0) ELSE ISNULL([UR_K見積書MF].[生販単価] * [UR_K見積書MF].[仕入条件２] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[約定条件１区分] = 2 THEN ISNULL([UR_K見積書MF].[約定条件１], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[約定条件１] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[約定条件２区分] = 2 THEN ISNULL([UR_K見積書MF].[約定条件２], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[約定条件２] / 100, 0) END)))
		 + (CASE WHEN [UR_K見積書MF].[役務収益区分] = 2 THEN ISNULL([UR_K見積書MF].[役務収益], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[役務収益] / 100, 0) END)
		 - (CASE WHEN [UR_K見積書MF].[物流費区分] = 2 THEN ISNULL([UR_K見積書MF].[物流費], 0) ELSE ISNULL([UR_K見積書MF].[納価] * [UR_K見積書MF].[物流費] / 100, 0) END)) * 100 / [UR_K見積書MF].[納価]
		 END AS [限界利益＜率＞]
		,[SVUR_K見積書].[温度帯名] AS [温度帯]
		,ISNULL([SVUR_K見積書].[賞味期間],'') AS [賞味期間]
		,ISNULL([SVUR_K見積書].[配送ロット数],'') AS [配送ロット]
		,ISNULL([UR_K見積書MF].[初回入庫日],'') AS [初回入荷日（開始日）]
		,ISNULL([UR_K見積書MF].[初回在庫数],'') AS [在庫数]
		,ISNULL([UR_K見積書MF].[在庫先],'') AS [在庫先]
		,CASE [UR_K見積書MF].[返品可否]
		 WHEN 1 THEN '可'
		 WHEN 2 THEN '否'
		 ELSE ''
		 END AS [返品可否]
		,ISNULL([UR_K見積書MF].[返品可否コメント],'') AS [返品可否（コメント）]
		,CASE [UR_K見積書MF].[規格書取得有無]
		 WHEN 1 THEN '有'
		 WHEN 2 THEN '無'
		 ELSE ''
		 END AS [規格書取得有無]
		,ISNULL([UR_K見積書MF].[規格書取得有無コメント],'') AS [規格書取得有無（コメント）]
		,ISNULL([UR_K見積書MF].[備考],'') AS [備考]
	FROM [SVUR_K見積書]
	LEFT JOIN [UR_K見積書HF]
	  ON [UR_K見積書HF].[見積書番号] = [SVUR_K見積書].[見積書番号]
	LEFT JOIN [UR_K見積書MF]
	  ON [UR_K見積書MF].[見積書番号] = [SVUR_K見積書].[見積書番号]
	 AND [UR_K見積書MF].[行番号] = [SVUR_K見積書].[行番号]
	WHERE
		[SESSIONID] = @varSessionID AND
		[作成日時] = @varCreateDate
	ORDER BY
		 [SVUR_K見積書].[見積書番号]
		,[SVUR_K見積書].[行番号]


END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
