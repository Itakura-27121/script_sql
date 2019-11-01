if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PK_SVK_買掛元帳登録_仕入伝票]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PK_SVK_買掛元帳登録_仕入伝票]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS OFF 
GO


CREATE PROCEDURE PK_SVK_買掛元帳登録_仕入伝票
	 @varSessionID varchar(20)					/* ｾｯｼｮﾝID */
	,@varCreateDateTime varchar(19)					/* 作成日時 */
	,@varServerName varchar(20)					/* ｻｰﾊﾞｰ名 */
	,@numKensakuJikkoUserKigyoCode numeric(8,0)	/* 検索実行ﾕｰｻﾞ企業CD */
	,@numKensakuJikkoUserTenpoCode numeric(4,0)	/* 検索実行ﾕｰｻﾞ店舗CD */
	,@varKensakuJikkoUserId varchar(8)			/* 検索実行ﾕｰｻﾞID */
	,@varShiireDateFrom varchar(10)				/* 仕入日From */
	,@varShiireDateTo varchar(10)				/* 仕入日To */
	,@numOutputTanni numeric(1,0)				/* 出力単位 */
	,@numKamoku numeric(1,0)					/* 科目 */
	,@numBumon numeric(1,0)						/* 部門 */
	,@numGyotai numeric(1,0)					/* 業態 */
	,@numChiku numeric(1,0)						/* 地区 */
	,@numKingakuDispKubun numeric(1,0)			/* 金額表示区分 */
	,@numChohyoSetting_FormatPage numeric(1,0)	/* 帳票設定_ページ番号 */
	,@numChohyoSetting_FormatDate numeric(1,0)	/* 帳票設定_出力日付 */
	,@numChohyoSetting_FormatTime numeric(1,0)	/* 帳票設定_出力時間 */
	,@numIsExistsSentakuShiiresaki numeric(1,0)	/* 仕入先選択ﾌﾗｸﾞ */
	,@numIsExistsSentakuTenpo numeric(1,0)		/* 店舗選択ﾌﾗｸﾞ */
	,@numIsExistsSentakuChiku numeric(1,0)		/* 地区選択ﾌﾗｸﾞ */
	,@numIsExistsSentakuGyotai numeric(1,0)		/* 業態選択ﾌﾗｸﾞ */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PK_SVK_買掛元帳登録_仕入伝票
 *	機能概要	: 買掛元帳プレビュー用の登録プロシージャ[仕入伝票登録]
 *	引数		: varSessionID						: セッションID
 *				: varCreateDateTime						: 作成日時
 *				: varServerName						: ｻｰﾊﾞｰ名
 *				: numKensakuJikkoUserKigyoCode		: 検索実行ﾕｰｻﾞ企業CD
 *				: numKensakuJikkoUserTenpoCode		: 検索実行ﾕｰｻﾞ店舗CD
 *				: varKensakuJikkoUserId 			: 検索実行ﾕｰｻﾞID
 *				: varShiireDateFrom 				: 仕入日From
 *				: varShiireDateTo 					: 仕入日To
 *				: numOutputTanni 					: 出力単位
 *				: numKamoku 						: 科目
 *				: numBumon 							: 部門
 *				: numGyotai 						: 業態
 *				: numChiku 							: 地区
 *				: numKingakuDispKubun 				: 金額表示区分
 *				: numChohyoSetting_FormatPage 		: 帳票設定_ページ番号
 *				: numChohyoSetting_FormatDate 		: 帳票設定_出力日付
 *				: numChohyoSetting_FormatTime 		: 帳票設定_出力時間
 *				: numIsExistsSentakuShiiresaki		: 仕入先選択ﾌﾗｸﾞ
 *				: numIsExistsSentakuTenpo 			: 店舗選択ﾌﾗｸﾞ
 *				: numIsExistsSentakuChiku 			: 地区選択ﾌﾗｸﾞ
 *				: numIsExistsSentakuGyotai			: 業態選択ﾌﾗｸﾞ
 *	戻値		: 0(成功) or ｴﾗｰｺｰﾄﾞ
 *	備考		: 
 *	更新履歴	: Rev 16.6.10 新規作成 by 藤本.
 ************************************************************************/

	DECLARE @agstrQuery				NVARCHAR(MAX)	-- SQL文
	DECLARE @xstrSqlHenpinBairitsu	NVARCHAR(100)
	
    SET @xstrSqlHenpinBairitsu = '(CASE WHEN W_PV_S_仕入伝票HF.伝票区分 = 1 THEN - 1 ELSE 1 END) '

    /* **************************************** */
    /* ********[W_PV_S_仕入伝票HF]の登録 ****** */
    /* **************************************** */
	SET @agstrQuery = ''	
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [W_PV_S_仕入伝票HF] ('
	SET @agstrQuery = @agstrQuery + '  [SESSIONID]'
	SET @agstrQuery = @agstrQuery + '  , [作成日時]'
	SET @agstrQuery = @agstrQuery + '  , [サーバー名]'
	SET @agstrQuery = @agstrQuery + '  , [企業CD]'
	SET @agstrQuery = @agstrQuery + '  , [企業伝票番号]'
	SET @agstrQuery = @agstrQuery + '  , [元企業伝票番号]'
	SET @agstrQuery = @agstrQuery + '  , [仕入先伝票番号]'
	SET @agstrQuery = @agstrQuery + '  , [店舗CD]'
	SET @agstrQuery = @agstrQuery + '  , [部門CD]'
	SET @agstrQuery = @agstrQuery + '  , [仕入先CD]'
	SET @agstrQuery = @agstrQuery + '  , [仕入先営業所CD]'
	SET @agstrQuery = @agstrQuery + '  , [科目CD]'
	SET @agstrQuery = @agstrQuery + '  , [発注日]'
	SET @agstrQuery = @agstrQuery + '  , [仕入日]'
	SET @agstrQuery = @agstrQuery + '  , [精算仕入日]'
	SET @agstrQuery = @agstrQuery + '  , [検品区分]'
	SET @agstrQuery = @agstrQuery + '  , [伝票区分]'
	SET @agstrQuery = @agstrQuery + '  , [支払区分]'
	SET @agstrQuery = @agstrQuery + '  , [店舗伝票合計金額]'
	SET @agstrQuery = @agstrQuery + '  , [店舗伝票外税対象金額]'
	SET @agstrQuery = @agstrQuery + '  , [店舗伝票外税消費税金額]'
	SET @agstrQuery = @agstrQuery + '  , [伝票合計金額]'
	SET @agstrQuery = @agstrQuery + '  , [伝票外税対象金額]'
	SET @agstrQuery = @agstrQuery + '  , [伝票外税消費税金額]'
	SET @agstrQuery = @agstrQuery + '  , [検品日時]'
	SET @agstrQuery = @agstrQuery + '  , [更新ﾌﾗｸﾞ]'
	SET @agstrQuery = @agstrQuery + '  , [伝票発行区分]'
	SET @agstrQuery = @agstrQuery + '  , [備考]'
	SET @agstrQuery = @agstrQuery + '  , [摘要設定]'
	SET @agstrQuery = @agstrQuery + '  , [ﾕｰｻﾞID]'
	SET @agstrQuery = @agstrQuery + '  , [更新日付]'
	SET @agstrQuery = @agstrQuery + ')'
	SET @agstrQuery = @agstrQuery + ' SELECT'
	SET @agstrQuery = @agstrQuery + '    ''' + @varSessionID +  ''' AS [SESSIONID] '
	SET @agstrQuery = @agstrQuery + '  , ''' + @varCreateDateTime + ''' AS [作成日時]'
	SET @agstrQuery = @agstrQuery + '  , ''' + @varServerName + ''' AS [サーバー名]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[企業CD]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[企業伝票番号]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[元企業伝票番号]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[仕入先伝票番号]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[店舗CD]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[部門CD]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[仕入先CD]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[仕入先営業所CD]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[科目CD]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[発注日]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[仕入日]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[精算仕入日]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[検品区分]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[伝票区分]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[支払区分]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[店舗伝票合計金額]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[店舗伝票外税対象金額]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[店舗伝票外税消費税金額]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[伝票合計金額]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[伝票外税対象金額]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[伝票外税消費税金額]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[検品日時]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[更新ﾌﾗｸﾞ]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[伝票発行区分]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[備考]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[摘要設定]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[ﾕｰｻﾞID]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票HF].[更新日付]'
	SET @agstrQuery = @agstrQuery + ' FROM S_仕入伝票HF'
	SET @agstrQuery = @agstrQuery + ' LEFT JOIN M_店舗 WITH (NOLOCK)'
	SET @agstrQuery = @agstrQuery + '      ON S_仕入伝票HF.企業CD = M_店舗.企業CD'
	SET @agstrQuery = @agstrQuery + '     AND S_仕入伝票HF.店舗CD = M_店舗.店舗CD'
	SET @agstrQuery = @agstrQuery + ' WHERE '
	SET @agstrQuery = @agstrQuery + '      S_仕入伝票HF.企業CD = ' + CONVERT(varchar,@numKensakuJikkoUserKigyoCode)
	SET @agstrQuery = @agstrQuery + '  AND S_仕入伝票HF.精算仕入日 BETWEEN ''' + @varShiireDateFrom + ''' AND ''' + @varShiireDateTo + ''''
	SET @agstrQuery = @agstrQuery + '  AND S_仕入伝票HF.支払区分 = 0 '

    If @numIsExistsSentakuShiiresaki = 1
	BEGIN
    	SET @agstrQuery = @agstrQuery + ' AND EXISTS ('
    	SET @agstrQuery = @agstrQuery + '   SELECT *'
    	SET @agstrQuery = @agstrQuery + '   FROM SVK_買掛元帳_検索条件_選択仕入先'
    	SET @agstrQuery = @agstrQuery + '  WHERE [SESSIONID] = ''' + @varSessionID +  ''''
    	SET @agstrQuery = @agstrQuery + '    AND [作成日時]  = ''' + @varCreateDateTime + ''''
    	SET @agstrQuery = @agstrQuery + '    AND [ｻｰﾊﾞｰ名]   = ''' + @varServerName + ''''
    	SET @agstrQuery = @agstrQuery + '    AND SVK_買掛元帳_検索条件_選択仕入先.[選択企業CD]    = S_仕入伝票HF.企業CD'
    	SET @agstrQuery = @agstrQuery + '    AND SVK_買掛元帳_検索条件_選択仕入先.[選択仕入先CD]  = S_仕入伝票HF.仕入先CD'
    	SET @agstrQuery = @agstrQuery + ' )'
    End

    If @numIsExistsSentakuTenpo = 1
	BEGIN
    	SET @agstrQuery = @agstrQuery + ' AND EXISTS ('
    	SET @agstrQuery = @agstrQuery + '   SELECT *'
    	SET @agstrQuery = @agstrQuery + '   FROM SVK_買掛元帳_検索条件_選択店舗'
    	SET @agstrQuery = @agstrQuery + '  WHERE [SESSIONID] = ''' + @varSessionID +  ''''
    	SET @agstrQuery = @agstrQuery + '    AND [作成日時]  = ''' + @varCreateDateTime + ''''
    	SET @agstrQuery = @agstrQuery + '    AND [ｻｰﾊﾞｰ名]   = ''' + @varServerName + ''''
    	SET @agstrQuery = @agstrQuery + '    AND SVK_買掛元帳_検索条件_選択店舗.[選択企業CD] = S_仕入伝票HF.企業CD'
    	SET @agstrQuery = @agstrQuery + '    AND SVK_買掛元帳_検索条件_選択店舗.[選択店舗CD] = S_仕入伝票HF.店舗CD'
    	SET @agstrQuery = @agstrQuery + ' )'
    End
	
    If @numIsExistsSentakuGyotai = 1
	BEGIN
    	SET @agstrQuery = @agstrQuery + ' AND EXISTS ('
    	SET @agstrQuery = @agstrQuery + '   SELECT *'
    	SET @agstrQuery = @agstrQuery + '   FROM SVK_買掛元帳_検索条件_選択業態'
    	SET @agstrQuery = @agstrQuery + '  WHERE [SESSIONID] = ''' + @varSessionID +  ''''
    	SET @agstrQuery = @agstrQuery + '    AND [作成日時]  = ''' + @varCreateDateTime + ''''
    	SET @agstrQuery = @agstrQuery + '    AND [ｻｰﾊﾞｰ名]   = ''' + @varServerName + ''''
    	SET @agstrQuery = @agstrQuery + '    AND SVK_買掛元帳_検索条件_選択業態.[選択企業CD]  = S_仕入伝票HF.企業CD'
    	SET @agstrQuery = @agstrQuery + '    AND SVK_買掛元帳_検索条件_選択業態.[選択業態CD]  = M_店舗.業態CD'
    	SET @agstrQuery = @agstrQuery + ' )'
    End

    If @numIsExistsSentakuChiku = 1
	BEGIN
    	SET @agstrQuery = @agstrQuery + ' AND EXISTS ('
    	SET @agstrQuery = @agstrQuery + '   SELECT *'
    	SET @agstrQuery = @agstrQuery + '   FROM SVK_買掛元帳_検索条件_選択地区'
    	SET @agstrQuery = @agstrQuery + '  WHERE [SESSIONID] = ''' + @varSessionID +  ''''
    	SET @agstrQuery = @agstrQuery + '    AND [作成日時]  = ''' + @varCreateDateTime + ''''
    	SET @agstrQuery = @agstrQuery + '    AND [ｻｰﾊﾞｰ名]   = ''' + @varServerName + ''''
    	SET @agstrQuery = @agstrQuery + '    AND SVK_買掛元帳_検索条件_選択地区.[選択企業CD]  = S_仕入伝票HF.企業CD'
    	SET @agstrQuery = @agstrQuery + '    AND SVK_買掛元帳_検索条件_選択地区.[選択地区CD]  = M_店舗.地区CD'
    	SET @agstrQuery = @agstrQuery + ' )'
    End

	-- SQL実行
	EXEC(@agstrQuery)
	IF @@error <> 0 GOTO ErrorProc
	
    /* **************************************** */
    /* ********[W_PV_S_仕入伝票MF]の登録 ****** */
    /* **************************************** */
	SET @agstrQuery = ''
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [W_PV_S_仕入伝票MF] ('
	SET @agstrQuery = @agstrQuery + '  SESSIONID'
	SET @agstrQuery = @agstrQuery + '  , [作成日時]'
	SET @agstrQuery = @agstrQuery + '  , [サーバー名]'
	SET @agstrQuery = @agstrQuery + '  , [企業CD]'
	SET @agstrQuery = @agstrQuery + '  , [企業伝票番号]'
	SET @agstrQuery = @agstrQuery + '  , [行番号]'
	SET @agstrQuery = @agstrQuery + '  , [企業食材CD]'
	SET @agstrQuery = @agstrQuery + '  , [業者食材CD]'
	SET @agstrQuery = @agstrQuery + '  , [発注数量]'
	SET @agstrQuery = @agstrQuery + '  , [出荷数量]'
	SET @agstrQuery = @agstrQuery + '  , [仕入数量]'
	SET @agstrQuery = @agstrQuery + '  , [店舗仕入単価]'
	SET @agstrQuery = @agstrQuery + '  , [店舗仕入金額]'
	SET @agstrQuery = @agstrQuery + '  , [仕入単価]'
	SET @agstrQuery = @agstrQuery + '  , [仕入金額]'
	SET @agstrQuery = @agstrQuery + '  , [摘要CD]'
	SET @agstrQuery = @agstrQuery + '  , [摘要文言]'
	SET @agstrQuery = @agstrQuery + '  , [ﾕｰｻﾞID]'
	SET @agstrQuery = @agstrQuery + '  , [更新日付]'
	SET @agstrQuery = @agstrQuery + ')'
	SET @agstrQuery = @agstrQuery + ' SELECT '
	SET @agstrQuery = @agstrQuery + '    ''' + @varSessionID +  ''' AS [SESSIONID] '
	SET @agstrQuery = @agstrQuery + '  , ''' + @varCreateDateTime + ''' AS [作成日時]'
	SET @agstrQuery = @agstrQuery + '  , ''' + @varServerName + ''' AS [サーバー名]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[企業CD]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[企業伝票番号]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[行番号]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[企業食材CD]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[業者食材CD]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[発注数量]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[出荷数量]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[仕入数量]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[店舗仕入単価]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[店舗仕入金額]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[仕入単価]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[仕入金額]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[摘要CD]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[摘要文言]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[ﾕｰｻﾞID]'
	SET @agstrQuery = @agstrQuery + '  , [S_仕入伝票MF].[更新日付]'
	SET @agstrQuery = @agstrQuery + ' FROM S_仕入伝票MF '
	SET @agstrQuery = @agstrQuery + ' WHERE EXISTS ('
	SET @agstrQuery = @agstrQuery + '  SELECT *'
	SET @agstrQuery = @agstrQuery + '  FROM W_PV_S_仕入伝票HF'
    SET @agstrQuery = @agstrQuery + '  WHERE [SESSIONID]    = ''' + @varSessionID +  ''''
    SET @agstrQuery = @agstrQuery + '    AND [作成日時]     = ''' + @varCreateDateTime + ''''
    SET @agstrQuery = @agstrQuery + '    AND [ｻｰﾊﾞｰ名]      = ''' + @varServerName + ''''
	SET @agstrQuery = @agstrQuery + '    AND [企業CD]       = S_仕入伝票MF.企業CD'
	SET @agstrQuery = @agstrQuery + '    AND [企業伝票番号] = S_仕入伝票MF.企業伝票番号'
	SET @agstrQuery = @agstrQuery + ')'

	-- SQL実行
	EXEC(@agstrQuery)
	IF @@error <> 0 GOTO ErrorProc

    /* **************************************** */
    /* ********[W_PV_M_企業食材]の登録 ******** */
    /* **************************************** */
	SET @agstrQuery = ''
	SET @agstrQuery = @agstrQuery + 'INSERT INTO [W_PV_M_企業食材] ('
	SET @agstrQuery = @agstrQuery + '  SESSIONID'
	SET @agstrQuery = @agstrQuery + '  , [作成日時]'
	SET @agstrQuery = @agstrQuery + '  , [サーバー名]'
	SET @agstrQuery = @agstrQuery + '  , [企業CD]'
	SET @agstrQuery = @agstrQuery + '  , [企業食材CD]'
	SET @agstrQuery = @agstrQuery + '  , [企業食材名称]'
	SET @agstrQuery = @agstrQuery + '  , [企業食材ｶﾅ名称]'
	SET @agstrQuery = @agstrQuery + '  , [半製品区分]'
	SET @agstrQuery = @agstrQuery + '  , [新仕入先開始日]'
	SET @agstrQuery = @agstrQuery + '  , [旧食材ID]'
	SET @agstrQuery = @agstrQuery + '  , [新食材ID]'
	SET @agstrQuery = @agstrQuery + '  , [大分類CD]'
	SET @agstrQuery = @agstrQuery + '  , [中分類CD]'
	SET @agstrQuery = @agstrQuery + '  , [配送区分]'
	SET @agstrQuery = @agstrQuery + '  , [配送部門CD]'
	SET @agstrQuery = @agstrQuery + '  , [調理単位CD]'
	SET @agstrQuery = @agstrQuery + '  , [調理倍率]'
	SET @agstrQuery = @agstrQuery + '  , [廃棄率]'
	SET @agstrQuery = @agstrQuery + '  , [仕入区分]'
	SET @agstrQuery = @agstrQuery + '  , [経費区分]'
	SET @agstrQuery = @agstrQuery + '  , [棚番CD]'
	SET @agstrQuery = @agstrQuery + '  , [本部在庫単位]'
	SET @agstrQuery = @agstrQuery + '  , [本部発注単位]'
	SET @agstrQuery = @agstrQuery + '  , [本部入数]'
	SET @agstrQuery = @agstrQuery + '  , [新振替単価開始日]'
	SET @agstrQuery = @agstrQuery + '  , [振替単価]'
	SET @agstrQuery = @agstrQuery + '  , [振替単価適用区分]'
	SET @agstrQuery = @agstrQuery + '  , [新振替単価]'
	SET @agstrQuery = @agstrQuery + '  , [新振替単価適用区分]'
	SET @agstrQuery = @agstrQuery + '  , [半製品原価]'
	SET @agstrQuery = @agstrQuery + '  , [本部配送ﾊﾟﾀｰﾝCD]'
	SET @agstrQuery = @agstrQuery + '  , [商品区分]'
	SET @agstrQuery = @agstrQuery + '  , [自社管理項目]'
	SET @agstrQuery = @agstrQuery + '  , [ロス管理対象区分]'
	SET @agstrQuery = @agstrQuery + '  , [新半製品開始日]'
	SET @agstrQuery = @agstrQuery + '  , [新半製品原価]'
	SET @agstrQuery = @agstrQuery + '  , [食材親CD]'
	SET @agstrQuery = @agstrQuery + '  , [半製品取扱開始日]'
	SET @agstrQuery = @agstrQuery + '  , [半製品取扱終了日]'
	SET @agstrQuery = @agstrQuery + '  , [ﾕｰｻﾞID]'
	SET @agstrQuery = @agstrQuery + '  , [更新日付]'
	SET @agstrQuery = @agstrQuery + ')'
	SET @agstrQuery = @agstrQuery + ' SELECT '
	SET @agstrQuery = @agstrQuery + '    ''' + @varSessionID +  ''' AS [SESSIONID] '
	SET @agstrQuery = @agstrQuery + '  , ''' + @varCreateDateTime + ''' AS [作成日時]'
	SET @agstrQuery = @agstrQuery + '  , ''' + @varServerName + ''' AS [サーバー名]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[企業CD]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[企業食材CD]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[企業食材名称]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[企業食材ｶﾅ名称]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[半製品区分]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[新仕入先開始日]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[旧食材ID]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[新食材ID]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[大分類CD]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[中分類CD]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[配送区分]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[配送部門CD]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[調理単位CD]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[調理倍率]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[廃棄率]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[仕入区分]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[経費区分]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[棚番CD]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[本部在庫単位]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[本部発注単位]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[本部入数]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[新振替単価開始日]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[振替単価]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[振替単価適用区分]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[新振替単価]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[新振替単価適用区分]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[半製品原価]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[本部配送ﾊﾟﾀｰﾝCD]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[商品区分]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[自社管理項目]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[ロス管理対象区分]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[新半製品開始日]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[新半製品原価]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[食材親CD]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[半製品取扱開始日]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[半製品取扱終了日]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[ﾕｰｻﾞID]'
	SET @agstrQuery = @agstrQuery + '  , [M_企業食材].[更新日付]'
	SET @agstrQuery = @agstrQuery + ' FROM M_企業食材 '
	SET @agstrQuery = @agstrQuery + ' WHERE EXISTS ('
	SET @agstrQuery = @agstrQuery + '  SELECT *'
	SET @agstrQuery = @agstrQuery + '  FROM W_PV_S_仕入伝票HF'
    SET @agstrQuery = @agstrQuery + '  WHERE [SESSIONID]    = ''' + @varSessionID +  ''''
    SET @agstrQuery = @agstrQuery + '    AND [作成日時]     = ''' + @varCreateDateTime + ''''
    SET @agstrQuery = @agstrQuery + '    AND [ｻｰﾊﾞｰ名]      = ''' + @varServerName + ''''
	SET @agstrQuery = @agstrQuery + '    AND [企業CD]       = M_企業食材.企業CD'
	SET @agstrQuery = @agstrQuery + '    AND [企業食材CD]   = M_企業食材.企業食材CD'
	SET @agstrQuery = @agstrQuery + ')'

	-- SQL実行
	EXEC(@agstrQuery)
	IF @@error <> 0 GOTO ErrorProc

    /* **************************************** */
    /* ********[SVK_買掛元帳]へ登録 *********** */
    /* **************************************** */
	SET @agstrQuery = ''	
	SET @agstrQuery = @agstrQuery + ' INSERT INTO [SVK_買掛元帳] ('
	SET @agstrQuery = @agstrQuery + '   SESSIONID'
	SET @agstrQuery = @agstrQuery + '   , [作成日時]'
	SET @agstrQuery = @agstrQuery + '   , [サーバー名]'
	SET @agstrQuery = @agstrQuery + '   , [企業CD]'
	SET @agstrQuery = @agstrQuery + '   , [企業名称]'
	SET @agstrQuery = @agstrQuery + '   , [企業CDL]'
	SET @agstrQuery = @agstrQuery + '   , [企業名称L]'
	SET @agstrQuery = @agstrQuery + '   , [仕入先CD]'
	SET @agstrQuery = @agstrQuery + '   , [仕入先名]'
	SET @agstrQuery = @agstrQuery + '   , [科目CD]'
	SET @agstrQuery = @agstrQuery + '   , [科目名称]'
	SET @agstrQuery = @agstrQuery + '   , [業態地区CD]'
	SET @agstrQuery = @agstrQuery + '   , [業態地区名称]'
	SET @agstrQuery = @agstrQuery + '   , [店舗CD]'
	SET @agstrQuery = @agstrQuery + '   , [店舗名称]'
	SET @agstrQuery = @agstrQuery + '   , [部門CD]'
	SET @agstrQuery = @agstrQuery + '   , [部門名称]'
	SET @agstrQuery = @agstrQuery + '   , [仕入区分]'
	SET @agstrQuery = @agstrQuery + '   , [仕入年月日]'
	SET @agstrQuery = @agstrQuery + '   , [伝票番号]'
	SET @agstrQuery = @agstrQuery + '   , [伝票区分]'
	SET @agstrQuery = @agstrQuery + '   , [行番号]'
	SET @agstrQuery = @agstrQuery + '   , [商品番号]'
	SET @agstrQuery = @agstrQuery + '   , [商品名]'
	SET @agstrQuery = @agstrQuery + '   , [単価]'
	SET @agstrQuery = @agstrQuery + '   , [数量]'
	SET @agstrQuery = @agstrQuery + '   , [仕入金額]'
	SET @agstrQuery = @agstrQuery + '   , [消費税額]'
	SET @agstrQuery = @agstrQuery + '   , [税計算区分]'
	SET @agstrQuery = @agstrQuery + '  )'
	SET @agstrQuery = @agstrQuery + '  SELECT'
	SET @agstrQuery = @agstrQuery + '    ''' + @varSessionID +  ''' AS [SESSIONID] '
	SET @agstrQuery = @agstrQuery + '  , ''' + @varCreateDateTime + ''' AS [作成日時]'
	SET @agstrQuery = @agstrQuery + '  , ''' + @varServerName + ''' AS [サーバー名]'
	SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.企業CD'
	SET @agstrQuery = @agstrQuery + '   , M_企業.企業略称'
	SET @agstrQuery = @agstrQuery + '   , CASE WHEN ISNULL(帳票表示設定.表示ﾌﾗｸﾞL,1) = 1'
	SET @agstrQuery = @agstrQuery + '          THEN W_PV_S_仕入伝票HF.企業CD'
	SET @agstrQuery = @agstrQuery + '          ELSE NULL END  '
	SET @agstrQuery = @agstrQuery + '   , CASE WHEN ISNULL(帳票表示設定.表示ﾌﾗｸﾞL,1) = 1'
	SET @agstrQuery = @agstrQuery + '     THEN CASE WHEN ISNULL(帳票表示設定.表示名称区分L,1) = 0'
	SET @agstrQuery = @agstrQuery + '               THEN M_企業.企業名称'
	SET @agstrQuery = @agstrQuery + '               ELSE M_企業.企業略称 END'
	SET @agstrQuery = @agstrQuery + '     ELSE NULL END'
	SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.仕入先CD'
	SET @agstrQuery = @agstrQuery + '   , M_企業仕入先.仕入先略称'

    If @numKamoku = 1
	BEGIN
	    SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.科目CD'
	    SET @agstrQuery = @agstrQuery + '   , M_科目.科目名称 AS 科目名称'
	END
    Else
	BEGIN
	    SET @agstrQuery = @agstrQuery + '   , 0 AS 科目CD'
	    SET @agstrQuery = @agstrQuery + '   , '''' AS 科目名称'
	END

    If @numGyotai = 1
	BEGIN
	    SET @agstrQuery = @agstrQuery + '   , M_業態.[業態CD] AS 業態地区CD'
	    SET @agstrQuery = @agstrQuery + '   , M_業態.[業態名称] AS 業態地区名称'
	END
    Else If @numChiku = 1
	BEGIN
	    SET @agstrQuery = @agstrQuery + '   , M_地区.[地区CD] AS 業態地区CD'
	    SET @agstrQuery = @agstrQuery + '   , M_地区.[地区名称] AS 業態地区名称'
	End
    Else
	BEGIN
	    SET @agstrQuery = @agstrQuery + '   , 0 AS 業態地区CD'
	    SET @agstrQuery = @agstrQuery + '   , '''' AS 業態地区名称'
	End

	SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.店舗CD'
	SET @agstrQuery = @agstrQuery + '   , M_店舗.店舗名称'

    If @numBumon = 1
	BEGIN
    	SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.部門CD'
    	SET @agstrQuery = @agstrQuery + '   , M_部門.部門名称 AS 部門名称'
	End
    Else
	BEGIN
    	SET @agstrQuery = @agstrQuery + '   , 0 AS 部門CD'
    	SET @agstrQuery = @agstrQuery + '   , '''' AS  部門名称'
	END

	SET @agstrQuery = @agstrQuery + '   , 0 AS 仕入区分'

    If @numOutputTanni = 0 Or @numOutputTanni = 1
    BEGIN
		--出力単位が伝票単位・伝票明細単位の場合
	    SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.精算仕入日'
	    SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.企業伝票番号'
	    SET @agstrQuery = @agstrQuery + '   , CASE WHEN W_PV_S_仕入伝票HF.伝票区分 = 1 THEN ''' + '返品' + ''''
	    SET @agstrQuery = @agstrQuery + '     ELSE CASE WHEN W_PV_S_仕入伝票HF.伝票区分 = 2 THEN ''' + '端数' + ''' ELSE '''' END '
	    SET @agstrQuery = @agstrQuery + '     END'
    END
    Else
    BEGIN
        --出力単位が店舗合計の場合
    	SET @agstrQuery = @agstrQuery + '   , '''' AS 仕入年月日'
    	SET @agstrQuery = @agstrQuery + '   , 0 AS 伝票番号'
    	SET @agstrQuery = @agstrQuery + '   , NULL AS 伝票区分'
    END

    If @numOutputTanni = 1
    BEGIN
        --出力単位が伝票明細単位の場合
	    SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票MF.行番号'
	    SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票MF.企業食材CD'
	    SET @agstrQuery = @agstrQuery + '   , W_PV_M_企業食材.企業食材名称'
        If @numKingakuDispKubun = 0
        	SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票MF.仕入単価'
        Else
        	SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票MF.店舗仕入単価'
        		
    	SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票MF.仕入数量'
    END
    Else
    BEGIN
        --出力単位が伝票単位・店舗合計の場合
	    SET @agstrQuery = @agstrQuery + '   , 0 AS 行番号'
	    SET @agstrQuery = @agstrQuery + '   , NULL AS 企業食材CD'
	    SET @agstrQuery = @agstrQuery + '   , NULL AS 企業食材名称'
	    SET @agstrQuery = @agstrQuery + '   , NULL AS 単価'
	    SET @agstrQuery = @agstrQuery + '   , NULL AS 仕入数量'
    END
		
	If @numOutputTanni = 1
    --出力単位が伝票明細単位の場合
        If @numKingakuDispKubun = 0
		BEGIN
			--本部単価
            SET @agstrQuery = @agstrQuery + ' , W_PV_S_仕入伝票MF.仕入金額 * ' + @xstrSqlHenpinBairitsu
            SET @agstrQuery = @agstrQuery + ' , CASE WHEN W_PV_S_仕入伝票MF.行番号 = 1'
            SET @agstrQuery = @agstrQuery + '   THEN W_PV_S_仕入伝票HF.伝票外税消費税金額 * ' + @xstrSqlHenpinBairitsu
            SET @agstrQuery = @agstrQuery + '   ELSE 0 END'
		END
        Else
		BEGIN
			--店舗単価
            SET @agstrQuery = @agstrQuery + ' , W_PV_S_仕入伝票MF.店舗仕入金額 * ' + @xstrSqlHenpinBairitsu
            SET @agstrQuery = @agstrQuery + ' , CASE WHEN W_PV_S_仕入伝票MF.行番号 = 1'
            SET @agstrQuery = @agstrQuery + '   THEN W_PV_S_仕入伝票HF.店舗伝票外税消費税金額 * ' + @xstrSqlHenpinBairitsu
            SET @agstrQuery = @agstrQuery + '   ELSE 0 END'
		END
	Else If @numOutputTanni = 0 
    --出力単位が伝票単位の場合
        If @numKingakuDispKubun = 0
		BEGIN
			--本部単価
            SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.伝票合計金額 * ' + @xstrSqlHenpinBairitsu
            SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.伝票外税消費税金額 * ' + @xstrSqlHenpinBairitsu
		END
        Else
		BEGIN
			--店舗単価
            SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.店舗伝票合計金額 * ' + @xstrSqlHenpinBairitsu
            SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.店舗伝票外税消費税金額 * ' + @xstrSqlHenpinBairitsu
		END
	Else
    --出力単位が店舗合計の場合
        If @numKingakuDispKubun = 0
		BEGIN
			--本部単価
            SET @agstrQuery = @agstrQuery + '   , SUM(W_PV_S_仕入伝票HF.伝票合計金額 * ' + @xstrSqlHenpinBairitsu + ')'
            SET @agstrQuery = @agstrQuery + '   , SUM(W_PV_S_仕入伝票HF.伝票外税消費税金額 * ' + @xstrSqlHenpinBairitsu + ')'
		END
		Else
		BEGIN
			--店舗単価
            SET @agstrQuery = @agstrQuery + '   , SUM(W_PV_S_仕入伝票HF.店舗伝票合計金額 * ' + @xstrSqlHenpinBairitsu + ')'
            SET @agstrQuery = @agstrQuery + '   , SUM(W_PV_S_仕入伝票HF.店舗伝票外税消費税金額 * ' + @xstrSqlHenpinBairitsu + ')'
		END


	SET @agstrQuery = @agstrQuery + '   , M_企業仕入先.消費税計算区分'

	SET @agstrQuery = @agstrQuery + '  FROM W_PV_S_仕入伝票HF WITH(NOLOCK)'

    If @numOutputTanni = 1
    --出力単位が伝票明細単位の場合
	BEGIN
    	SET @agstrQuery = @agstrQuery + '  INNER JOIN W_PV_S_仕入伝票MF WITH (NOLOCK)'
		SET @agstrQuery = @agstrQuery + '      ON W_PV_S_仕入伝票MF.[SESSIONID] = ''' + @varSessionID +  ''''
		SET @agstrQuery = @agstrQuery + '     AND W_PV_S_仕入伝票MF.[作成日時]  = ''' + @varCreateDateTime + ''''
		SET @agstrQuery = @agstrQuery + '     AND W_PV_S_仕入伝票MF.[ｻｰﾊﾞｰ名]   = ''' + @varServerName + ''''
    	SET @agstrQuery = @agstrQuery + '     AND W_PV_S_仕入伝票HF.企業CD       = W_PV_S_仕入伝票MF.企業CD'
    	SET @agstrQuery = @agstrQuery + '     AND W_PV_S_仕入伝票HF.企業伝票番号 = W_PV_S_仕入伝票MF.企業伝票番号'
    	SET @agstrQuery = @agstrQuery + '  LEFT JOIN W_PV_M_企業食材 WITH (NOLOCK)'
		SET @agstrQuery = @agstrQuery + '      ON W_PV_M_企業食材.[SESSIONID] = ''' + @varSessionID +  ''''
		SET @agstrQuery = @agstrQuery + '     AND W_PV_M_企業食材.[作成日時]  = ''' + @varCreateDateTime + ''''
		SET @agstrQuery = @agstrQuery + '     AND W_PV_M_企業食材.[ｻｰﾊﾞｰ名]   = ''' + @varServerName + ''''
    	SET @agstrQuery = @agstrQuery + '     AND W_PV_M_企業食材.企業CD     = W_PV_S_仕入伝票MF.企業CD'
    	SET @agstrQuery = @agstrQuery + '     AND W_PV_M_企業食材.企業食材CD = W_PV_S_仕入伝票MF.企業食材CD'
	END

	SET @agstrQuery = @agstrQuery + '   LEFT JOIN M_企業 WITH (NOLOCK)'
	SET @agstrQuery = @agstrQuery + '      ON W_PV_S_仕入伝票HF.企業CD = M_企業.企業CD'
	SET @agstrQuery = @agstrQuery + '   LEFT JOIN M_企業仕入先 WITH (NOLOCK)'
	SET @agstrQuery = @agstrQuery + '      ON W_PV_S_仕入伝票HF.企業CD   = M_企業仕入先.企業CD'
	SET @agstrQuery = @agstrQuery + '     AND W_PV_S_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD'
	SET @agstrQuery = @agstrQuery + '   LEFT JOIN M_店舗 WITH (NOLOCK)'
	SET @agstrQuery = @agstrQuery + '      ON W_PV_S_仕入伝票HF.企業CD = M_店舗.企業CD'
	SET @agstrQuery = @agstrQuery + '     AND W_PV_S_仕入伝票HF.店舗CD = M_店舗.店舗CD'

    If @numGyotai = 1
	BEGIN
    	SET @agstrQuery = @agstrQuery + '   LEFT JOIN M_業態 WITH (NOLOCK)'
    	SET @agstrQuery = @agstrQuery + '      ON M_店舗.企業CD = M_業態.企業CD'
    	SET @agstrQuery = @agstrQuery + '     AND M_店舗.業態CD = M_業態.業態CD'
	END
    Else If @numChiku = 1
	BEGIN
    	SET @agstrQuery = @agstrQuery + '   LEFT JOIN M_地区 WITH (NOLOCK)'
    	SET @agstrQuery = @agstrQuery + '      ON M_店舗.企業CD = M_地区.企業CD'
    	SET @agstrQuery = @agstrQuery + '     AND M_店舗.地区CD = M_地区.地区CD'
	END

    If @numKamoku = 1
	BEGIN
    	SET @agstrQuery = @agstrQuery + '   LEFT JOIN M_科目 WITH (NOLOCK)'
    	SET @agstrQuery = @agstrQuery + '      ON W_PV_S_仕入伝票HF.企業CD = M_科目.企業CD'
    	SET @agstrQuery = @agstrQuery + '     AND W_PV_S_仕入伝票HF.科目CD = M_科目.科目CD'
    End

    If @numBumon = 1
	BEGIN
    	SET @agstrQuery = @agstrQuery + '   LEFT JOIN M_部門 WITH (NOLOCK)'
    	SET @agstrQuery = @agstrQuery + '      ON W_PV_S_仕入伝票HF.企業CD = M_部門.企業CD'
    	SET @agstrQuery = @agstrQuery + '     AND W_PV_S_仕入伝票HF.店舗CD = M_部門.店舗CD'
    	SET @agstrQuery = @agstrQuery + '     AND W_PV_S_仕入伝票HF.部門CD = M_部門.部門CD'
    End

    --帳票表示設定のJOIN
	SET @agstrQuery = @agstrQuery + '  LEFT JOIN ('
	SET @agstrQuery = @agstrQuery + '     SELECT TOP 1'
	SET @agstrQuery = @agstrQuery + '        企業CD'
	SET @agstrQuery = @agstrQuery + '      , 表示ﾌﾗｸﾞL'
	SET @agstrQuery = @agstrQuery + '      , 表示名称区分L'
	SET @agstrQuery = @agstrQuery + '     FROM M_帳票表示設定'
	SET @agstrQuery = @agstrQuery + '     WHERE 企業CD = ' + CONVERT(varchar,@numKensakuJikkoUserKigyoCode)
	SET @agstrQuery = @agstrQuery + '       AND (店舗CD = 0 OR 店舗CD = 1)'
    --優先順位：店舗CD=1(本部) > 店舗CD=0(基本設定)
	SET @agstrQuery = @agstrQuery + '     ORDER BY 店舗CD DESC'
	SET @agstrQuery = @agstrQuery + '  ) 帳票表示設定'
	SET @agstrQuery = @agstrQuery + '  ON W_PV_S_仕入伝票HF.企業CD = 帳票表示設定.企業CD'

    SET @agstrQuery = @agstrQuery + '  WHERE W_PV_S_仕入伝票HF.[SESSIONID] = ''' + @varSessionID +  ''''
    SET @agstrQuery = @agstrQuery + '    AND W_PV_S_仕入伝票HF.[作成日時]  = ''' + @varCreateDateTime + ''''
    SET @agstrQuery = @agstrQuery + '    AND W_PV_S_仕入伝票HF.[ｻｰﾊﾞｰ名]   = ''' + @varServerName + ''''

	If @numOutputTanni = 2
    --出力単位が店舗合計の場合、GROUP化
	BEGIN
    	SET @agstrQuery = @agstrQuery + ' GROUP BY'
    	SET @agstrQuery = @agstrQuery + '   M_企業.企業略称'
    	SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.企業CD'
    	SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.仕入先CD'
    	SET @agstrQuery = @agstrQuery + '   , M_企業仕入先.仕入先略称'
    	SET @agstrQuery = @agstrQuery + '   , M_企業仕入先.消費税計算区分'
    	SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.店舗CD'
    	SET @agstrQuery = @agstrQuery + '   , M_店舗.店舗名称'
        If @numGyotai = 1
		BEGIN
        	SET @agstrQuery = @agstrQuery + '   , M_業態.[業態CD]'
        	SET @agstrQuery = @agstrQuery + '   , M_業態.[業態名称]'
		END
        Else If @numChiku = 1
		BEGIN
        	SET @agstrQuery = @agstrQuery + '   , M_地区.[地区CD]'
        	SET @agstrQuery = @agstrQuery + '   , M_地区.[地区名称]'
		END

        If @numKamoku = 1
		BEGIN
        	SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.科目CD'
        	SET @agstrQuery = @agstrQuery + '   , M_科目.科目名称'
        End

        If @numBumon = 1
		BEGIN
        	SET @agstrQuery = @agstrQuery + '   , W_PV_S_仕入伝票HF.部門CD'
        	SET @agstrQuery = @agstrQuery + '   , M_部門.部門名称'
        End

    	SET @agstrQuery = @agstrQuery + '   , CASE WHEN ISNULL(帳票表示設定.表示ﾌﾗｸﾞL,1) = 1'
    	SET @agstrQuery = @agstrQuery + '          THEN W_PV_S_仕入伝票HF.企業CD'
    	SET @agstrQuery = @agstrQuery + '          ELSE NULL END  '
    	SET @agstrQuery = @agstrQuery + '   , CASE WHEN ISNULL(帳票表示設定.表示ﾌﾗｸﾞL,1) = 1'
    	SET @agstrQuery = @agstrQuery + '     THEN CASE WHEN ISNULL(帳票表示設定.表示名称区分L,1) = 0'
    	SET @agstrQuery = @agstrQuery + '               THEN M_企業.企業名称'
    	SET @agstrQuery = @agstrQuery + '               ELSE M_企業.企業略称 END'
    	SET @agstrQuery = @agstrQuery + '     ELSE NULL END'
    End

	-- SQL実行
	EXEC(@agstrQuery)
	IF @@error <> 0 GOTO ErrorProc

	Return 0

/* エラー時処理 */
ErrorProc:
	RETURN @@error

END
GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
