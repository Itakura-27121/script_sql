if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PUR_Kアップロードレイアウト]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PUR_Kアップロードレイアウト]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PUR_Kアップロードレイアウト
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
	,@varKijunbi varchar(8)				/* 基準日  (※使用しないが、SFP050.exe対策のため) */
	,@varKaikeiTani varchar(2)			/* 会計単位(※使用しないが、SFP050.exe対策のため) */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PUR_Kアップロードレイアウト
 *	機能概要	: 見積入力・見積検索のダウンロード用プロシージャ
 *				: [アップロードレイアウト]
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *				: varKijunbi		: 基準日  (※使用しないが、SFP050.exe対策のため)
 *				: varKaikeiTani		: 会計単位(※使用しないが、SFP050.exe対策のため)
 *	戻値		: 成否
 *	備考		: 
 *	更新履歴	: Rev 12.11.20 新規作成 by 神田
 ************************************************************************/

	SELECT
		 CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN '0' ELSE '' END AS [見積書削除フラグ]
		-- UR_K見積書HF の項目
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[見積書番号] ELSE '' END AS [見積書番号]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN '[' + [UR_K見積書HF].[会計単位] + ']' ELSE '' END AS [会計単位]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN CONVERT(varchar,[UR_K見積書HF].[見積先]) ELSE '' END AS [見積先]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN '[' + [UR_K見積書HF].[得意先コード] + ']' ELSE '' END AS [得意先CD]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[得意先表示名] ELSE '' END AS [得意先表示名]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[得意先担当者名] ELSE '' END AS [得意先担当者名]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[提出日] ELSE '' END AS [提出日]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[単価基準日] ELSE '' END AS [単価基準日]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[見積有効期限] ELSE '' END AS [見積有効期限]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[納品場所] ELSE '' END AS [納品場所]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[支払条件] ELSE '' END AS [支払条件]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[見積者住所１] ELSE '' END AS [見積者住所１]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[見積者住所２] ELSE '' END AS [見積者住所２]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[見積者名] ELSE '' END AS [見積者名]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[見積者TEL] ELSE '' END AS [見積者TEL]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[見積者FAX] ELSE '' END AS [見積者FAX]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[見積者メールアドレス] ELSE '' END AS [見積者メールアドレス]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[摘要] ELSE '' END AS [摘要]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書HF].[備考] ELSE '' END AS [ヘッダキーワード]
		,CASE WHEN ([UR_K見積書MF].[行番号] = 1 OR [UR_K見積書MF].[行番号] IS NULL) AND [WUR_K_見積検索結果].[行番号] = 0 THEN CONVERT(varchar,[UR_K見積書HF].[発行区分]) ELSE '' END AS [発行区分]
		-- UR_K見積書MF の項目
		,CASE WHEN ISNULL([UR_K見積書MF].[国分商品コード], '')   = '' THEN '' ELSE '[' + ISNULL([UR_K見積書MF].[国分商品コード], '') + ']' END AS [国分商品コード]
		,CASE WHEN ISNULL([UR_K見積書MF].[見積先商品コード], '') = '' THEN '' ELSE '[' + ISNULL([UR_K見積書MF].[見積先商品コード], '') + ']' END AS [見積先商品コード]
		,CASE WHEN ISNULL([UR_K見積書MF].[ＪＡＮコード], '')     = '' THEN '' ELSE '[' + ISNULL([UR_K見積書MF].[ＪＡＮコード], '') + ']' END AS [ＪＡＮコード]
		,[UR_K見積書MF].[商品名称] AS [商品名称]
		,[UR_K見積書MF].[規格] AS [規格]
		,[UR_K見積書MF].[入数] AS [入数]
		,CASE WHEN [UR_K見積書MF].[単位]   = 0 THEN NULL ELSE [UR_K見積書MF].[単位] END AS [単位]
		,CASE WHEN [UR_K見積書MF].[温度帯] = 0 THEN NULL ELSE [UR_K見積書MF].[温度帯] END AS [温度帯]
		,[UR_K見積書MF].[賞味期間] AS [賞味期間]
		,CASE WHEN [UR_K見積書MF].[賞味期間単位] = 0 THEN NULL ELSE [UR_K見積書MF].[賞味期間単位] END AS [賞味期間単位]
		,[UR_K見積書MF].[配送ロット数] AS [配送ロット数]
		,CASE WHEN [UR_K見積書MF].[配送ロット数単位] = 0 THEN NULL ELSE [UR_K見積書MF].[配送ロット数単位] END AS [配送ロット数単位]
		,CASE WHEN [UR_K見積書MF].[PBNBサイン]       = 0 THEN NULL ELSE [UR_K見積書MF].[PBNBサイン] END AS [PBNBサイン]
		,CASE WHEN [UR_K見積書MF].[配送形態]         = 0 THEN NULL ELSE [UR_K見積書MF].[配送形態] END AS [配送形態]
		,CASE WHEN ISNULL([UR_K見積書MF].[メーカーコード],'') = '' THEN '' ELSE '[' + ISNULL([UR_K見積書MF].[メーカーコード],'') + ']' END AS [メーカーコード]
		,[UR_K見積書MF].[メーカー表示名称] AS [メーカー表示名称]
		,CASE WHEN ISNULL([UR_K見積書MF].[仕入先コード],'')   = '' THEN '' ELSE '[' + ISNULL([UR_K見積書MF].[仕入先コード],'') + ']' END AS [仕入先コード]
		,[UR_K見積書MF].[仕入先表示名称] AS [仕入先表示名称]
		,[UR_K見積書MF].[生販単価] AS [生販単価]
		,[UR_K見積書MF].[納価] AS [納価]
		,[UR_K見積書MF].[仕入割戻区分] AS [仕入割戻区分]
		,[UR_K見積書MF].[仕入割戻] AS [仕入割戻]
		,[UR_K見積書MF].[仕入条件１区分] AS [仕入条件１区分]
		,[UR_K見積書MF].[仕入条件１] AS [仕入条件１]
		,[UR_K見積書MF].[仕入条件２区分] AS [仕入条件２区分]
		,[UR_K見積書MF].[仕入条件２] AS [仕入条件２]
		,[UR_K見積書MF].[約定条件１区分] AS [約定条件１区分]
		,[UR_K見積書MF].[約定条件１] AS [約定条件１]
		,[UR_K見積書MF].[約定条件２区分] AS [約定条件２区分]
		,[UR_K見積書MF].[約定条件２] AS [約定条件２]
		,[UR_K見積書MF].[売上割戻区分] AS [売上割戻区分]
		,[UR_K見積書MF].[売上割戻] AS [売上割戻]
		,[UR_K見積書MF].[役務収益区分] AS [役務収益区分]
		,[UR_K見積書MF].[役務収益] AS [役務収益]
		,[UR_K見積書MF].[物流費区分] AS [物流費区分]
		,[UR_K見積書MF].[物流費] AS [物流費]
		,[UR_K見積書MF].[売上総利益] AS [売上総利益額]
		,[UR_K見積書MF].[売上総利益率] AS [売上総利益率]
		,[UR_K見積書MF].[限界利益] AS [限界利益額]
		,[UR_K見積書MF].[限界利益率] AS [限界利益率]
		,[UR_K見積書MF].[備考] AS [備考]
		,[UR_K見積書MF].[キーワード] AS [明細キーワード]
		,[UR_K見積書MF].[初回入庫日] AS [初回入庫日]
		,[UR_K見積書MF].[初回在庫数] AS [初回在庫数]
		,[UR_K見積書MF].[在庫先] AS [在庫先]
		,[UR_K見積書MF].[出庫単位] AS [出庫単位]
		,CASE WHEN [UR_K見積書MF].[返品可否]       = 0 THEN NULL ELSE [UR_K見積書MF].[返品可否] END AS [返品可否]
		,[UR_K見積書MF].[返品可否コメント] AS [返品可否(コメント)]
		,CASE WHEN [UR_K見積書MF].[規格書取得有無] = 0 THEN NULL ELSE [UR_K見積書MF].[規格書取得有無] END AS [規格書取得有無]
		,[UR_K見積書MF].[規格書取得有無コメント] AS [規格書取得有無(コメント)]
		,CASE WHEN [UR_K見積書MF].[採用情報]       = 0 THEN NULL ELSE [UR_K見積書MF].[採用情報] END AS [採用情報]
		,[UR_K見積書MF].[採用情報コメント] AS [採用情報(コメント)]
		,[UR_K見積書MF].[採用日付] AS [採用日]
		,'e' AS [行終了フラグ]
	FROM [WUR_K_見積検索結果]
		INNER JOIN [UR_K見積書HF]
			    ON [UR_K見積書HF].[見積書番号] = [WUR_K_見積検索結果].[見積書番号]
			   AND [UR_K見積書HF].[仕入先CD]   = @varShiiresakiCd
		 LEFT JOIN [UR_K見積書MF]
			    ON [UR_K見積書MF].[見積書番号] = [UR_K見積書HF].[見積書番号]
			   AND [UR_K見積書MF].[行番号]     = CASE WHEN [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書MF].[行番号] ELSE [WUR_K_見積検索結果].[行番号] END
			   AND [UR_K見積書MF].[仕入先CD]   = [UR_K見積書HF].[仕入先CD]
	WHERE
		[WUR_K_見積検索結果].[SESSIONID] = @varSessionID AND
		[WUR_K_見積検索結果].[作成日時] = @varCreateDate AND
		[WUR_K_見積検索結果].[選択フラグ] = 1 AND
		[UR_K見積書HF].[削除フラグ] = 0
	ORDER BY
		 [WUR_K_見積検索結果].[表示順]
		,[UR_K見積書MF].[行番号]
	

/* エラー時処理 */
Error_Exit:

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
