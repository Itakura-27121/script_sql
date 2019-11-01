if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PUR_K見積書内部連絡連携レイアウト]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PUR_K見積書内部連絡連携レイアウト]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PUR_K見積書内部連絡連携レイアウト
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
	,@varKijunbi varchar(8)				/* 基準日  (※使用しないが、SFP050.exe対策のため) */
	,@varKaikeiTani varchar(2)			/* 会計単位(※使用しないが、SFP050.exe対策のため) */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PUR_K見積書内部連絡連携レイアウト
 *	機能概要	: 見積入力・見積検索のダウンロード用プロシージャ
 *				: [内部連絡連携レイアウト]
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *				: varKijunbi		: 基準日  (※使用しないが、SFP050.exe対策のため)
 *				: varKaikeiTani		: 会計単位(※使用しないが、SFP050.exe対策のため)
 *	戻値		: 成否
 *	備考		: 
 *	更新履歴	: Rev 12.11.19 新規作成 by 神田
 ************************************************************************/

	SELECT
		 [UR_K見積書MF].[国分商品コード] AS [KKコード]
		,[UR_K見積書MF].[ＪＡＮコード] AS [JANコード]
		,[UR_K見積書MF].[見積先商品コード] AS [先方商品コード]
		,[UR_K見積書MF].[商品名称] AS [商品名]
		,[UR_K見積書MF].[入数] AS [入数]
		,CASE WHEN [UR_K見積書MF].[配送形態] = 0 THEN NULL ELSE [UR_K見積書MF].[配送形態] END AS [配送形態区分コード]
		,'' AS [商流区分コード]
		,'' AS [連絡区分コード]
		,'' AS [登録区分コード]
		,[UR_K見積書MF].[納価] AS [納価]
		,'' AS [店頭売価]
		,[UR_K見積書HF].[単価基準日] AS [定番価格適用開始日]
		,'' AS [特売適用開始日]
		,'' AS [特売適用終了日]
		,'' AS [発注ロット]
		,'' AS [発注ロット適用開始日]
		,'' AS [カット年月日]
		,'' AS [取扱店舗数]
		,'' AS [計画数]
		,'' AS [分類コード／品別番号]
		,'' AS [先方カテゴリー]
		,'' AS [納入期限(期間)]
		,'' AS [納入期限(D/M/Y)]
		,'' AS [販売期限(期間)]
		,'' AS [販売期限(D/M/Y)]
		,'' AS [賞味期限(期間)]
		,'' AS [賞味期限(D/M/Y)]
		,'' AS [小分け対象]
		,'' AS [初回導入条件(金額)]
		,'' AS [初回導入条件(開始日)]
		,'' AS [初回導入条件(終了日)]
		,'' AS [ITFコード]
		,'' AS [備考情報]
		,'' AS [ケース単価使用サイン]
		,'' AS [ケース出荷サイン]
		,'' AS [直送サイン]
		,'' AS [伝票用先方商品コード]
		,'' AS [先方入数]
		,'' AS [容量単位]
		,'' AS [データコントロール]
		,'' AS [細目]
		,'' AS [メーカー名漢字]
		,'' AS [メーカー名カナ]
	FROM [WUR_K_見積検索結果]
		INNER JOIN [UR_K見積書HF]
			    ON [UR_K見積書HF].[見積書番号] = [WUR_K_見積検索結果].[見積書番号]
			   AND [UR_K見積書HF].[仕入先CD]   = @varShiiresakiCd
		INNER JOIN [UR_K見積書MF]
			    ON [UR_K見積書MF].[見積書番号] = [UR_K見積書HF].[見積書番号]
			   AND [UR_K見積書MF].[行番号]     = CASE WHEN [WUR_K_見積検索結果].[行番号] = 0 THEN [UR_K見積書MF].[行番号] ELSE [WUR_K_見積検索結果].[行番号] END
			   AND [UR_K見積書MF].[仕入先CD]   = [UR_K見積書HF].[仕入先CD]
	WHERE
		[WUR_K_見積検索結果].[SESSIONID] = @varSessionID AND
		[WUR_K_見積検索結果].[作成日時] = @varCreateDate AND
		[WUR_K_見積検索結果].[選択フラグ] = 1 AND
		[UR_K見積書MF].[採用情報] = 1 AND
		[UR_K見積書HF].[削除フラグ] = 0
	ORDER BY
		[WUR_K_見積検索結果].[表示順]
	

/* エラー時処理 */
Error_Exit:

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
