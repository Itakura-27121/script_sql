if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_見積書出力]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_見積書出力]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PM_見積書出力
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PM_見積書出力
 *	機能概要	: 見積書標準ﾌｫｰﾏｯﾄ(Excel)の出力で使用するプロシージャ
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *	戻値		: 成否
 *	備考		: 
 *	更新履歴	: Rev 12.10.26 No.12_008 国分(見積作成支援) 新規作成 by 吉村
 *	            : Rev 12.12.14 賞味期限→賞味期間 by 吉村
 ************************************************************************/

	SELECT
		 [SVUR_K見積書].[見積書番号] AS [シート名]
		,[SVUR_K見積書].[見積先]
		,[SVUR_K見積書].[見積先担当者]
		,[SVUR_K見積書].[提出日]
		,[SVUR_K見積書].[見積書番号]
		,[SVUR_K見積書].[見積有効期限]
		,[SVUR_K見積書].[納品場所]
		,[SVUR_K見積書].[支払条件]
		,[SVUR_K見積書].[見積者住所１]
		,[SVUR_K見積書].[見積者住所２]
		,[SVUR_K見積書].[見積者名]
		,CASE WHEN ISNULL([SVUR_K見積書].[見積者TEL], '') = '' THEN '' ELSE 'ＴＥＬ　' + [SVUR_K見積書].[見積者TEL] END AS [見積者TEL]
		,CASE WHEN ISNULL([SVUR_K見積書].[見積者FAX], '') = '' THEN '' ELSE 'ＦＡＸ　' + [SVUR_K見積書].[見積者FAX] END AS [見積者FAX]
		,CASE WHEN ISNULL([SVUR_K見積書].[見積者メールアドレス], '') = '' THEN '' ELSE 'e-mail　' + [SVUR_K見積書].[見積者メールアドレス] END AS [見積者メールアドレス]
		,CASE WHEN ISNULL([SVUR_K見積書].[摘要], '') = '' THEN '' ELSE [SVUR_K見積書].[摘要] END AS [摘要]
		,[SVUR_K見積書].[行番号]
		,[SVUR_K見積書].[見積先商品コード]
		,[SVUR_K見積書].[国分商品コード]
		,[SVUR_K見積書].[メーカー表示名称]
		,[SVUR_K見積書].[商品名]
		,[SVUR_K見積書].[規格]
		,[SVUR_K見積書].[入数]
		,[SVUR_K見積書].[納価]
		,[SVUR_K見積書].[単位名]
		,[SVUR_K見積書].[温度帯名]
		,[SVUR_K見積書].[PBNBサイン名]
		,[SVUR_K見積書].[賞味期間]
		,[SVUR_K見積書].[配送ロット数]
		,[SVUR_K見積書].[備考] AS [備考]
	FROM [SVUR_K見積書]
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
