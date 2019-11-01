if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PS_割戻詳細情報更新_軽減税率対応]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PS_割戻詳細情報更新_軽減税率対応]
GO

SET QUOTED_IDENTIFIER ON 
GO

SET ANSI_NULLS ON 
GO

CREATE PROCEDURE PS_割戻詳細情報更新_軽減税率対応
	 @KigyoCd        numeric(8,0)	/* 企業CD */
	,@ShiiresakiCd   numeric(8,0)   /* 仕入先CD */
	,@ShoriYM        varchar(7)     /* 処理月度 */
    ,@ShoriDateFrom  varchar(10)    /* 期間From */
    ,@ShoriDateTo    varchar(10)    /* 期間To */
    ,@ExecuteUserId  nvarchar(8)    /* 実行ﾕｰｻﾞID */
    ,@CalculateKubun int = 1        /* 割戻計算区分 デフォルト値は 1 (TRUE) */
    ,@ProcMode       int            /* 処理モード (0:買掛締 1:割戻計算（企業ログオン） 2:割戻計算（仕入先ログオン）) */
    ,@ProcId         int            /* ログテーブルの処理ID */
AS
/************************************************************************
 *  オブジェクト: [PS_割戻詳細情報更新_軽減税率対応]
 *  機能概要    : 割戻詳細情報の更新（軽減税率対応版）
 *  引数        : @KigyoCd            : 企業CD
 *              : @ShiiresakiCd       : 仕入先CD
 *              : @ShoriYM            : 処理月度
 *              : @ShoriDateFrom      : 期間From
 *              : @ShoriDataTo        : 期間To
 *              : @ExecuteUserId      : 実行ﾕｰｻﾞID
 *  戻り値      : エラーコード（正常時０）
 *  備考        : PS_割戻詳細情報更新.sql を元に作成
 *  更新履歴    : Rev 19.5.24  No.18_015 軽減税率対応(s-57) by 鈴木
 ************************************************************************/

SET NoCount ON

/*------------------*/
/*		定義		*/
/*------------------*/
BEGIN
	DECLARE @varCreateDateTime                 varchar(19)     /* 作成日時 */
	DECLARE @varAspitId                        nvarchar(60)    /* AspitID */
	DECLARE @intChkNum                         int             /* 存在チェック用 */
	DECLARE @varChkDate_1                      varchar(19)     /* 更新日付比較用 */
	DECLARE @varChkDate_2                      varchar(19)     /* 更新日付比較用 */
	DECLARE @intError                          int             /* エラーコード */
	DECLARE @intNumOfWS                        int             /* 登録したWS_割戻詳細の件数 */
	DECLARE @numDenpyoNumber                   numeric(8, 0)   /* 伝票番号 */
	DECLARE @varSystemDateTime                 varchar(19)     /* 更新日付 */
	SET     @varSystemDateTime  = CONVERT(varchar, GETDATE(), 111) + ' ' + CONVERT(varchar, GETDATE(), 108)

	/* M_割戻基本設定 の設定情報 */
	DECLARE @numMKihon_WariTankaKeta           numeric(1, 0)   /* 割戻単価桁数（0:1円 1:小数第1位 2:小数第2位） */
	DECLARE @numMKihon_WariTankaShoriKbn       numeric(1, 0)   /* 割戻単価端数処理（0:切捨て 1:四捨五入 2:切上げ） */
	DECLARE @numMKihon_WariMoneyKeta           numeric(1, 0)   /* 割戻金額計算単位（0:伝票単位 1:日単位 2:期間） */
	DECLARE @numMKihon_WariMoneyShoriKbn       numeric(1, 0)   /* 割戻金額端数処理（0:切捨て 1:四捨五入 2:切上げ） */
	DECLARE @numMKihon_OutputTenpoCd           numeric(4, 0)   /* 割戻伝票出力店舗CD */
	DECLARE @numMKihon_OutputBumonCd           numeric(4, 0)   /* 割戻伝票出力部門CD */
	DECLARE @numMKihon_DenpyoOutputKbn         numeric(1, 0)   /* 割戻伝票出力区分（0:本部 1：店舗部門単位） */
	DECLARE @numMKihon_SpecialJyokenKbn        numeric(1, 0)   /* 特殊条件区分（0:物流区分を利用しない 1:物流区分を利用する） */
	DECLARE @numMKihon_WariMoneyTaxKbn         numeric(1, 0)   /* 割戻金額税率区分（1:標準税率 2:税率毎の請求額で按分 3:取引税率に準拠） */

	/* WS_割戻詳細のセンターフィー伝票番号更新処理用 */
	DECLARE @numWSStandardTaxRate                  money           /* 消費税率（標準） */
	DECLARE @numWSReducedTaxRate                   money           /* 消費税率（軽減） */
	DECLARE @numWSKigyoCd                          numeric(8, 0)   /* 企業CD */
	DECLARE @numWSShiiresakiCd                     numeric(8, 0)   /* 仕入先CD */
	DECLARE @numWSTenpoCd                          numeric(4, 0)   /* 店舗CD */
	DECLARE @numWSBumonCd                          numeric(4, 0)   /* 部門CD */
	DECLARE @numWSShiiresakiEigyoCd                numeric(8, 0)   /* 仕入先営業所CD */
	DECLARE @numWSKamokuCd                         numeric(8, 0)   /* 科目CD */
	DECLARE @numWSCenterFee                        numeric(8, 0)   /* センターフィー伝票番号 */
	DECLARE @varWSStandardTaxFood_KigyoShokuzaiCd  nvarchar(13)    /* 標準税率計上食材_企業食材CD */
	DECLARE @varWSStandardTaxFood_GyoshaShokuzaiCd nvarchar(13)    /* 標準税率計上食材_業者食材CD */
	DECLARE @numWSStandardTaxFood_TenpoTanka       money           /* 標準税率計上食材_店舗割戻額 */
	DECLARE @varWSReducedTaxFood_KigyoShokuzaiCd   nvarchar(13)    /* 軽減税率計上食材_企業食材CD */
	DECLARE @varWSReducedTaxFood_GyoshaShokuzaiCd  nvarchar(13)    /* 軽減税率計上食材_業者食材CD */
	DECLARE @numWSReducedTaxFood_TenpoTanka        money           /* 軽減税率計上食材_店舗割戻額 */
	DECLARE @varWSHikazeiFood_KigyoShokuzaiCd      nvarchar(13)    /* 非課税計上食材_企業食材CD */
	DECLARE @varWSHikazeiFood_GyoshaShokuzaiCd     nvarchar(13)    /* 非課税計上食材_業者食材CD */
	DECLARE @numWSHikazeiFood_TenpoTanka           money           /* 非課税計上食材_店舗割戻額 */
	DECLARE @numWSWarimodoshi                      money           /* 食材割戻額 */
	DECLARE @numWSWarimodoshi_StandardTax          money           /* 食材割戻額_標準税率分 */
	DECLARE @numWSWarimodoshi_ReducedTax           money           /* 食材割戻額_軽減税率分 */
	DECLARE @numWSWarimodoshi_Hikazei              money           /* 食材割戻額_非課税分 */
	DECLARE @numWSShiireMoney                      money           /* 仕入金額 */
	DECLARE @numWSShiireMoney_StandardTax          money           /* 仕入金額_標準税率分 */
	DECLARE @numWSShiireMoney_ReducedTax           money           /* 仕入金額_軽減税率分 */
	DECLARE @numWSShiireMoney_Hikazei              money           /* 仕入金額_非課税分 */

END

/***************************************************
    ログテーブルのチェック
 ***************************************************/
BEGIN

SET @varAspitId = NULL
BEGIN
IF @ProcMode = 0
BEGIN
    SELECT
        @varCreateDateTime = 作成日時
       ,@varAspitId = AspitID
    FROM
        L_買掛締処理ログ
    WHERE
        処理ID = @ProcId
END
ELSE
BEGIN
    SELECT
        @varCreateDateTime = 作成日時
       ,@varAspitId = AspitID
    FROM
        L_割戻計算処理ログ
    WHERE
        処理ID = @ProcId    
END
END
/* レコードが取得できない場合はエラーとする */
IF @varAspitId IS NULL
    RETURN 100

END

/***************************************************
    締・仮締のチェック
 ***************************************************/
BEGIN

	/* 本締のチェック */
	SET @intChkNum = NULL
	SELECT 
		@intChkNum = 企業CD
	FROM 
		S_買掛締F WITH(NOLOCK)
	WHERE 
		企業CD        = @KigyoCd
	AND 仕入先CD      = @ShiiresakiCd
	AND 買掛締年月日 >= @ShoriDateTo

	IF @intChkNum IS NOT NULL 
		RETURN 0

	/* 仮締のチェック */
	SET @intChkNum = NULL
	SELECT 
		@intChkNum = S_買掛仮締F.企業CD
	FROM 
		S_買掛仮締F WITH(NOLOCK)
	INNER JOIN
		M_企業仕入先 WITH(NOLOCK)
	ON
		M_企業仕入先.企業CD   = S_買掛仮締F.企業CD
	AND M_企業仕入先.仕入先CD = S_買掛仮締F.仕入先CD
	WHERE 
		S_買掛仮締F.企業CD           = @KigyoCd
	AND S_買掛仮締F.仕入先CD         = @ShiiresakiCd
	AND S_買掛仮締F.買掛締年月日    >= @ShoriDateTo
	AND M_企業仕入先.買掛締承認区分 <> 0

	IF @intChkNum IS NOT NULL 
		RETURN 0

END


/***************************************************
    データの追加・更新・削除チェック
 ***************************************************/
BEGIN

	/* S_割戻詳細から最新の更新日付を取得する */
	SET @varChkDate_1 = NULL
	SELECT TOP 1
		@varChkDate_1 = 更新日付
	FROM
		S_割戻詳細 WITH(NOLOCK)
	WHERE
		企業CD = @KigyoCd
	AND 仕入先CD = @ShiiresakiCd
	AND 精算仕入日 BETWEEN @ShoriDateFrom AND @ShoriDateTo
	ORDER BY
		更新日付 DESC

	/* S_仕入伝票HFから最新の更新日付を取得する */
	SET @varChkDate_2 = NULL
	SELECT TOP 1
		@varChkDate_2 = 更新日付
	FROM
		S_仕入伝票HF WITH(NOLOCK)
	WHERE
		企業CD = @KigyoCd
	AND 仕入先CD = @ShiiresakiCd
	AND 精算仕入日 BETWEEN @ShoriDateFrom AND @ShoriDateTo
	ORDER BY
		更新日付 DESC

	/* S_仕入先伝票HF.更新日付 > S_割戻詳細.更新日付
	   のとき、伝票が訂正・取消されたと判断する */
	IF @varChkDate_2 > @varChkDate_1 OR @varChkDate_1 IS NULL
		GOTO Begin_Procedure

	/* M_割戻基本設定から最新の更新日付を取得する */
	SET @varChkDate_2 = NULL
	SELECT TOP 1
		@varChkDate_2 = 更新日付
	FROM
		M_割戻基本設定 WITH(NOLOCK)
	WHERE
		企業CD = @KigyoCd
	AND 仕入先CD = @ShiiresakiCd
	ORDER BY
		更新日付 DESC

	/* M_割戻基本設定.更新日付 > S_割戻詳細.更新日付
	   のとき、割戻マスタが変更されたと判断する */
	IF @varChkDate_2 > @varChkDate_1
		GOTO Begin_Procedure

	/* M_割戻価格設定から最新の更新日付を取得する */
	SET @varChkDate_2 = NULL
	SELECT TOP 1
		@varChkDate_2 = 更新日付
	FROM
		M_割戻価格設定 WITH(NOLOCK)
	WHERE
		企業CD = @KigyoCd
	AND 仕入先CD = @ShiiresakiCd
	AND ((開始日 <= @ShoriDateFrom AND 終了日 >= @ShoriDateFrom) OR (開始日 <= @ShoriDateTo AND 終了日 >= @ShoriDateTo))
	ORDER BY
		更新日付 DESC

	/* M_割戻価格設定.更新日付 > S_割戻詳細.更新日付
	   のとき、割戻マスタが追加・変更されたと判断する */
	IF @varChkDate_2 > @varChkDate_1
		GOTO Begin_Procedure

	/* M_履歴_割戻価格設定から最新の変更日付を取得する */
	SET @varChkDate_2 = NULL
	SELECT TOP 1
		@varChkDate_2 = 変更日付
	FROM
		M_履歴_割戻価格設定 WITH(NOLOCK)
	WHERE
		企業CD = @KigyoCd
	AND 仕入先CD = @ShiiresakiCd
	AND ((開始日 <= @ShoriDateFrom AND 終了日 >= @ShoriDateFrom) OR (開始日 <= @ShoriDateTo AND 終了日 >= @ShoriDateTo))
	ORDER BY
		変更日付 DESC

	/* M_履歴_割戻価格設定.変更日付 > S_割戻詳細.更新日付
	   のとき、割戻マスタが削除されたと判断する */
	IF @varChkDate_2 > @varChkDate_1
		GOTO Begin_Procedure

	/* 割戻計算の必要なし */
	RETURN 0

END

Begin_Procedure:


/***************************************************
    M_割戻価格設定の取得
 ***************************************************/
BEGIN
    SELECT @numMKihon_WariTankaKeta      = 割戻単価桁数
	     , @numMKihon_WariTankaShoriKbn  = 割戻単価端数処理
	     , @numMKihon_WariMoneyKeta      = 割戻金額計算単位
	     , @numMKihon_WariMoneyShoriKbn  = 割戻金額端数処理
	     , @numMKihon_OutputTenpoCd      = 割戻伝票出力店舗CD
	     , @numMKihon_OutputBumonCd      = 割戻伝票出力部門CD
	     , @numMKihon_DenpyoOutputKbn    = 割戻伝票出力区分
	     , @numMKihon_SpecialJyokenKbn   = 特殊条件区分
	     , @numMKihon_WariMoneyTaxKbn    = 割戻金額税率区分
      FROM M_割戻基本設定 WITH(NOLOCK)
     WHERE 企業CD = @KigyoCd
       AND 仕入先CD = @ShiiresakiCd

	/* 設定が存在しなければ割戻計算をしない */
	IF @numMKihon_WariTankaKeta is Null
	    RETURN 0
END


/***************************************************
    ワークテーブルの事前削除
 ***************************************************/
BEGIN

	/* WS_割戻詳細 */
	DELETE
	  FROM WS_割戻詳細
	 WHERE 作成日時 = @varCreateDateTime
	   AND AspitID = @varAspitId

	/* WS_割戻計算結果 */
	DELETE
	  FROM WS_割戻計算結果
	 WHERE 作成日時 = @varCreateDateTime
	   AND AspitID = @varAspitId

	/* W_消費税計算_伝票単位HF */
	DELETE
	  FROM W_消費税計算_伝票単位HF
	 WHERE 作成日時 = @varCreateDateTime
	   AND AspitID = @varAspitId

	/* W_消費税計算_伝票単位MF */
	DELETE
	  FROM W_消費税計算_伝票単位MF
	 WHERE 作成日時 = @varCreateDateTime
	   AND AspitID = @varAspitId

END

/***************************************************
    WS_割戻詳細の登録・更新
 ***************************************************/
BEGIN

	INSERT INTO
		WS_割戻詳細 (
			作成日時
		   ,AspitID
		   ,企業CD
		   ,仕入先CD
		   ,月度
		   ,企業伝票番号
		   ,センターフィー伝票番号
		   ,店舗CD
		   ,部門CD
		   ,行番号
		   ,企業食材CD
		   ,業者食材CD
		   ,仕入先営業所CD
		   ,科目CD
		   ,大分類CD
		   ,仕入日
		   ,精算仕入日
		   ,伝票区分
		   ,支払区分
		   ,仕入数量
		   ,仕入単価
		   ,税抜仕入単価
		   ,仕入金額
		   ,割戻後食材単価
		   ,割戻後食材金額
		   ,割戻単価
		   ,食材割戻額
		   ,割戻適用レベル
		   ,価格設定
		   ,価格
		   ,割戻単価桁数
		   ,割戻単価端数処理
		   ,割戻金額計算単位
		   ,割戻金額端数処理
		   ,消費税率
		   ,消費税区分
		   ,消費税率区分
		   ,ﾕｰｻﾞID
		   ,更新日付
		)
	SELECT
		@varCreateDateTime
	   ,@varAspitId
	   ,@KigyoCd
	   ,S_仕入伝票HF.仕入先CD
	   ,@ShoriYM
	   ,S_仕入伝票HF.企業伝票番号
	   ,0
	   ,S_仕入伝票HF.店舗CD
	   ,S_仕入伝票HF.部門CD
	   ,S_仕入伝票MF.行番号
	   ,S_仕入伝票MF.企業食材CD
	   ,S_仕入伝票MF.業者食材CD
	   ,S_仕入伝票HF.仕入先営業所CD
	   ,S_仕入伝票HF.科目CD
	   ,M_企業食材.大分類CD
	   ,S_仕入伝票HF.仕入日
	   ,S_仕入伝票HF.精算仕入日
	   ,S_仕入伝票HF.伝票区分
	   ,S_仕入伝票HF.支払区分
	   ,CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN S_仕入伝票MF.仕入数量 * (-1) ELSE S_仕入伝票MF.仕入数量 END
	   ,S_仕入伝票MF.仕入単価
	   ,S_仕入伝票MF.税抜単価
	   ,0
	   ,0
	   ,0
	   ,0
	   ,0
	   ,9
	   ,0
	   ,0
	   ,@numMKihon_WariTankaKeta
	   ,@numMKihon_WariTankaShoriKbn
	   ,@numMKihon_WariMoneyKeta
	   ,@numMKihon_WariMoneyShoriKbn
	   ,CASE WHEN S_仕入伝票MF.消費税率区分 = 0 THEN S_仕入伝票ｻﾌﾞHF.消費税率_軽減 ELSE S_仕入伝票ｻﾌﾞHF.消費税率 END AS 消費税率
	   ,S_仕入伝票MF.消費税区分
	   ,S_仕入伝票MF.消費税率区分
	   ,@ExecuteUserId
	   ,@varSystemDateTime
	FROM
		S_仕入伝票HF WITH(NOLOCK)
	LEFT JOIN
		S_仕入伝票ｻﾌﾞHF WITH(NOLOCK)
	ON
		S_仕入伝票ｻﾌﾞHF.企業CD       = S_仕入伝票HF.企業CD
	AND S_仕入伝票ｻﾌﾞHF.企業伝票番号 = S_仕入伝票HF.企業伝票番号
	INNER JOIN
		S_仕入伝票MF WITH(NOLOCK)
	ON
		S_仕入伝票MF.企業CD       = S_仕入伝票HF.企業CD
	AND S_仕入伝票MF.企業伝票番号 = S_仕入伝票HF.企業伝票番号
	INNER JOIN
		M_企業食材 WITH(NOLOCK)
	ON
		M_企業食材.企業CD = S_仕入伝票HF.企業CD
	AND M_企業食材.企業食材CD = S_仕入伝票MF.企業食材CD
	INNER JOIN
		M_企業 WITH(NOLOCK)
	ON
		M_企業.企業CD = S_仕入伝票HF.企業CD
	WHERE
		S_仕入伝票HF.企業CD        = @KigyoCd
	AND S_仕入伝票HF.仕入先CD      = @ShiiresakiCd
	AND S_仕入伝票HF.精算仕入日 BETWEEN @ShoriDateFrom AND @ShoriDateTo
	AND S_仕入伝票HF.伝票区分 IN (0, 1)
	AND S_仕入伝票MF.仕入数量 <> 0
	AND S_仕入伝票MF.仕入単価 <> 0
	AND NOT EXISTS
		(
		SELECT
			*
		FROM
			S_ｾﾝﾀｰﾌｨｰ伝票 WITH(NOLOCK)
		WHERE
			S_ｾﾝﾀｰﾌｨｰ伝票.企業CD = S_仕入伝票HF.企業CD
		AND S_ｾﾝﾀｰﾌｨｰ伝票.企業伝票番号 = S_仕入伝票HF.企業伝票番号
		)

	/* 登録件数の取得 */
	SET @intNumOfWS = 0
	SELECT
		@intNumOfWS = COUNT(*)
	FROM
		WS_割戻詳細 WITH(NOLOCK)
	WHERE
		企業CD = @KigyoCd
	AND 仕入先CD = @ShiiresakiCd
	AND 作成日時 = @varCreateDateTime
	AND AspitID = @varAspitId

	IF @intNumOfWS > 0
	BEGIN
		/* 割戻適用レベル・価格の更新（レベル別） */
		UPDATE
			WS_割戻詳細
		SET
			割戻適用レベル = 2
		   ,価格設定 = M_割戻価格設定.価格設定
		   ,価格 = M_割戻価格設定.価格
		FROM
			WS_割戻詳細 WITH(NOLOCK)
		INNER JOIN
			M_割戻価格設定 WITH(NOLOCK)
		ON
			M_割戻価格設定.企業CD = WS_割戻詳細.企業CD
		AND M_割戻価格設定.仕入先CD = WS_割戻詳細.仕入先CD
		AND WS_割戻詳細.割戻適用レベル = 9
		AND M_割戻価格設定.大分類CD = WS_割戻詳細.大分類CD
		AND M_割戻価格設定.企業食材CD = WS_割戻詳細.企業食材CD
		AND M_割戻価格設定.業者食材CD = WS_割戻詳細.業者食材CD
		AND WS_割戻詳細.精算仕入日 BETWEEN M_割戻価格設定.開始日 AND M_割戻価格設定.終了日
		WHERE
			WS_割戻詳細.企業CD = @KigyoCd
		AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
		AND WS_割戻詳細.作成日時 = @varCreateDateTime
		AND WS_割戻詳細.AspitID = @varAspitId

		UPDATE
			WS_割戻詳細
		SET
			割戻適用レベル = 1
		   ,価格設定 = M_割戻価格設定.価格設定
		   ,価格 = M_割戻価格設定.価格
		FROM
			WS_割戻詳細 WITH(NOLOCK)
		INNER JOIN
			M_割戻価格設定 WITH(NOLOCK)
		ON
			M_割戻価格設定.企業CD = WS_割戻詳細.企業CD
		AND M_割戻価格設定.仕入先CD = WS_割戻詳細.仕入先CD
		AND WS_割戻詳細.割戻適用レベル = 9
		AND M_割戻価格設定.大分類CD = WS_割戻詳細.大分類CD
		AND ((M_割戻価格設定.企業食材CD <> WS_割戻詳細.企業食材CD AND M_割戻価格設定.企業食材CD = '')
			 OR (M_割戻価格設定.業者食材CD <> WS_割戻詳細.業者食材CD AND M_割戻価格設定.業者食材CD = ''))
		AND WS_割戻詳細.精算仕入日 BETWEEN M_割戻価格設定.開始日 AND M_割戻価格設定.終了日
		WHERE
			WS_割戻詳細.企業CD = @KigyoCd
		AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
		AND WS_割戻詳細.作成日時 = @varCreateDateTime
		AND WS_割戻詳細.AspitID = @varAspitId

		UPDATE
			WS_割戻詳細
		SET
			割戻適用レベル = 0
		   ,価格設定 = M_割戻価格設定.価格設定
		   ,価格 = M_割戻価格設定.価格
		FROM
			WS_割戻詳細 WITH(NOLOCK)
		INNER JOIN
			M_割戻価格設定 WITH(NOLOCK)
		ON
			M_割戻価格設定.企業CD = WS_割戻詳細.企業CD
		AND M_割戻価格設定.仕入先CD = WS_割戻詳細.仕入先CD
		AND WS_割戻詳細.割戻適用レベル = 9
		AND M_割戻価格設定.大分類CD <> WS_割戻詳細.大分類CD AND M_割戻価格設定.大分類CD = 0
		AND ((M_割戻価格設定.企業食材CD <> WS_割戻詳細.企業食材CD AND M_割戻価格設定.企業食材CD = '')
			 OR (M_割戻価格設定.業者食材CD <> WS_割戻詳細.業者食材CD AND M_割戻価格設定.業者食材CD = ''))
		AND WS_割戻詳細.精算仕入日 BETWEEN M_割戻価格設定.開始日 AND M_割戻価格設定.終了日
		WHERE
			WS_割戻詳細.企業CD = @KigyoCd
		AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
		AND WS_割戻詳細.作成日時 = @varCreateDateTime
		AND WS_割戻詳細.AspitID = @varAspitId

		/* 割戻価格設定の無いレコードがあれば削除 */
		DELETE FROM
			WS_割戻詳細
		WHERE
			WS_割戻詳細.割戻適用レベル = 9
		AND WS_割戻詳細.企業CD = @KigyoCd
		AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
		AND WS_割戻詳細.作成日時 = @varCreateDateTime
		AND WS_割戻詳細.AspitID = @varAspitId
	END

END


/***************************************************
    ｾﾝﾀｰﾌｨｰ伝票を作成する場合、ｾﾝﾀｰﾌｨｰ伝票番号の付番
 ***************************************************/
IF @CalculateKubun = 1 AND @intNumOfWS > 0
BEGIN


    /* センターフィー伝票番号の取得 */
    UPDATE
        WS_割戻詳細
    SET
        センターフィー伝票番号 =
        ISNULL
        (
            (
            SELECT
                S_ｾﾝﾀｰﾌｨｰ伝票.企業伝票番号
            FROM
                S_ｾﾝﾀｰﾌｨｰ伝票 WITH(NOLOCK)
            INNER JOIN
                S_仕入伝票HF WITH(NOLOCK)
            ON
                S_仕入伝票HF.企業CD = S_ｾﾝﾀｰﾌｨｰ伝票.企業CD
            AND S_仕入伝票HF.企業伝票番号 = S_ｾﾝﾀｰﾌｨｰ伝票.企業伝票番号
            WHERE
                S_ｾﾝﾀｰﾌｨｰ伝票.企業CD = WS_割戻詳細.企業CD
            AND S_ｾﾝﾀｰﾌｨｰ伝票.年月   = @ShoriYM
            AND S_仕入伝票HF.店舗CD = CASE WHEN @numMKihon_DenpyoOutputKbn = 1 THEN WS_割戻詳細.店舗CD ELSE @numMKihon_OutputTenpoCd END
            AND S_仕入伝票HF.部門CD = CASE WHEN @numMKihon_DenpyoOutputKbn = 1 THEN WS_割戻詳細.部門CD ELSE @numMKihon_OutputBumonCd END
            )
        , 0)
    WHERE
        WS_割戻詳細.企業CD   = @KigyoCd
    AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
    AND WS_割戻詳細.作成日時 = @varCreateDateTime
    AND WS_割戻詳細.AspitID  = @varAspitId

    /* センターフィー伝票番号の更新 */
    SELECT
        @numDenpyoNumber = MIN(センターフィー伝票番号)
    FROM
        WS_割戻詳細 WITH(NOLOCK)
    WHERE
        企業CD   = @KigyoCd
    AND 仕入先CD = @ShiiresakiCd
    AND 作成日時 = @varCreateDateTime
    AND AspitID  = @varAspitId

    IF @numDenpyoNumber = 0
    BEGIN
        /* M_企業からセンターフィー伝票番号の取得 */
        SET @numWSCenterFee = NULL
        SELECT
            @numWSCenterFee = CASE WHEN 仕入最終伝票番号 >= 仕入終了伝票番号
                                THEN 仕入開始伝票番号 - 1
                                ELSE 仕入最終伝票番号
                                END
        FROM
            M_企業
        WHERE
            企業CD = @KigyoCd

        BEGIN
            DECLARE @numTenpoCd numeric(4, 0)
			DECLARE @numBumonCd numeric(4, 0)
			IF @numMKihon_DenpyoOutputKbn = 1
            BEGIN
                /* ｾﾝﾀｰﾌｨｰ伝票作成単位の店舗部門リストを抽出 */
                DECLARE TenpoListForMakeCenterFee CURSOR FOR
                SELECT DISTINCT
                    店舗CD
                    ,部門CD
                FROM
                    WS_割戻詳細
                WHERE
                    WS_割戻詳細.企業CD = @KigyoCd
                AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
                AND WS_割戻詳細.作成日時 = @varCreateDateTime
                AND WS_割戻詳細.AspitID = @varAspitId
                AND WS_割戻詳細.センターフィー伝票番号 = 0
                ORDER BY
                    店舗CD, 部門CD

                OPEN TenpoListForMakeCenterFee
                FETCH NEXT FROM TenpoListForMakeCenterFee
                INTO @numTenpoCd, @numBumonCd

                /* 店舗部門単位でカウントアップしながらセンターフィー伝票番号を更新 */
                WHILE @@FETCH_STATUS = 0
                BEGIN
                    SET @numWSCenterFee = @numWSCenterFee + 1
                    UPDATE
                        WS_割戻詳細
                    SET
                        センターフィー伝票番号 = @numWSCenterFee
                    WHERE
                        企業CD   = @KigyoCd
                    AND 仕入先CD = @ShiiresakiCd
                    AND 店舗CD   = @numTenpoCd
                    AND 部門CD   = @numBumonCd
                    AND 作成日時 = @varCreateDateTime
                    AND AspitID  = @varAspitId

                    FETCH NEXT FROM TenpoListForMakeCenterFee
                    INTO @numTenpoCd, @numBumonCd
                END

                CLOSE TenpoListForMakeCenterFee
                DEALLOCATE TenpoListForMakeCenterFee
            END
            ELSE
            BEGIN
                SET @numWSCenterFee = @numWSCenterFee + 1
                UPDATE
                    WS_割戻詳細
                SET
                    センターフィー伝票番号 = @numWSCenterFee
                WHERE
                    企業CD = @KigyoCd
                AND 仕入先CD = @ShiiresakiCd
                AND 作成日時 = @varCreateDateTime
                AND AspitID = @varAspitId
            END
        END
        /* 仕入最終伝票番号の更新 */
        UPDATE
            M_企業
        SET
            仕入最終伝票番号 = @numWSCenterFee
        WHERE
            企業CD = @KigyoCd

    END
END


/***************************************************
    WS_割戻詳細の更新（金額系の計算）
 ***************************************************/
IF @intNumOfWS > 0
BEGIN
    /* 仕入金額の計算 */
    UPDATE
        WS_割戻詳細
    SET
        WS_割戻詳細.仕入金額 = dbo.fn_金額計算_整数端数処理(税抜仕入単価 * 仕入数量, 1, M_企業仕入先.合計端数処理区分)
    FROM
        WS_割戻詳細
    LEFT JOIN
        M_企業仕入先 WITH(NOLOCK)
    ON
        M_企業仕入先.企業CD = WS_割戻詳細.企業CD
    AND M_企業仕入先.仕入先CD = WS_割戻詳細.仕入先CD
    WHERE
        WS_割戻詳細.企業CD = @KigyoCd
    AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
    AND WS_割戻詳細.作成日時 = @varCreateDateTime
    AND WS_割戻詳細.AspitID = @varAspitId


    /* 割戻後食材単価 */
    UPDATE
        WS_割戻詳細
    SET
        割戻後食材単価 = dbo.fn_金額計算_小数端数処理((税抜仕入単価 - CASE WHEN 価格設定 = 1 THEN (税抜仕入単価 * 価格 * 0.01) ELSE 価格 END), 割戻単価桁数 + 1, 割戻単価端数処理)
    WHERE
        WS_割戻詳細.企業CD = @KigyoCd
    AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
    AND WS_割戻詳細.作成日時 = @varCreateDateTime
    AND WS_割戻詳細.AspitID = @varAspitId

    /* 割戻単価 */
    UPDATE
        WS_割戻詳細
    SET
        割戻単価 = 税抜仕入単価 - 割戻後食材単価
    WHERE
        WS_割戻詳細.企業CD = @KigyoCd
    AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
    AND WS_割戻詳細.作成日時 = @varCreateDateTime
    AND WS_割戻詳細.AspitID = @varAspitId

    /* 割戻後食材金額 */
    UPDATE
        WS_割戻詳細
    SET
        割戻後食材金額 = dbo.fn_金額計算_整数端数処理(割戻後食材単価 * 仕入数量, 1, 割戻金額端数処理)
    WHERE
            WS_割戻詳細.企業CD = @KigyoCd
        AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
        AND WS_割戻詳細.作成日時 = @varCreateDateTime
        AND WS_割戻詳細.AspitID = @varAspitId

    /* 食材割戻額 */
    UPDATE
        WS_割戻詳細
    SET
        食材割戻額 = 仕入金額 - 割戻後食材金額
    WHERE
        WS_割戻詳細.企業CD = @KigyoCd
    AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
    AND WS_割戻詳細.作成日時 = @varCreateDateTime
    AND WS_割戻詳細.AspitID = @varAspitId
END


/***************************************************
    税率毎の割戻金額、消費税の計算
 ***************************************************/
BEGIN

	/* 消費税率の取得 */
    BEGIN
		SELECT @numWSStandardTaxRate = CASE WHEN @ShoriDateTo >= M_コントロール.新消費税開始日 THEN M_コントロール.新消費税率 ELSE M_コントロール.旧消費税率 END
			 , @numWSReducedTaxRate  = CASE WHEN @ShoriDateTo >= M_コントロール.新消費税開始日 THEN M_コントロール.新軽減税率 ELSE M_コントロール.旧軽減税率 END
		  FROM M_コントロール
	END

	/* 割戻金額計算のための情報取得 */
	BEGIN
		DECLARE CenterFeeDataList CURSOR FOR
		SELECT WS_割戻詳細.企業CD
			 , WS_割戻詳細.仕入先CD
			 , CASE WHEN @numMKihon_DenpyoOutputKbn = 1 THEN WS_割戻詳細.店舗CD ELSE @numMKihon_OutputTenpoCd END AS 店舗CD
			 , CASE WHEN @numMKihon_DenpyoOutputKbn = 1 THEN WS_割戻詳細.部門CD ELSE @numMKihon_OutputBumonCd END AS 部門CD
			 , ISNULL(M_仕入先営業所設定.営業所CD, 0) AS 営業所CD
			 , IsNull(M_大分類_標準税率.科目CD, 0) AS 科目CD
			 --WS_消費税計算_伝票単位のキー重複を考慮して、割戻伝票を作成しない場合は「店舗CD + 部門CD」をｾﾝﾀｰﾌｨｰ伝票番号とする
			 , CASE WHEN WS_割戻詳細.センターフィー伝票番号 <> 0
			        THEN WS_割戻詳細.センターフィー伝票番号
					ELSE CASE WHEN @numMKihon_DenpyoOutputKbn = 1
					          THEN RIGHT('0000' + CONVERT(VARCHAR, [WS_割戻詳細].[店舗CD]), 4) + RIGHT('0000' + CONVERT(VARCHAR, [WS_割戻詳細].[部門CD]), 4)
							  ELSE 0
						 END
			   END
			 --標準税率計上食材 の情報（未設定の場合は仮の値をセット）
			 , CASE WHEN IsNull(M_ｾﾝﾀｰﾌｨｰ.企業食材CD_標準税率          , '') <> '' THEN M_ｾﾝﾀｰﾌｨｰ.企業食材CD_標準税率           ELSE 'TEMP01' END AS 企業食材CD_標準税率
			 , CASE WHEN IsNull(VM_店舗使用食材一覧_標準税率.業者食材CD, '') <> '' THEN VM_店舗使用食材一覧_標準税率.業者食材CD ELSE 'TEMP01' END AS 業者食材CD_標準税率
			 , IsNull(CASE WHEN (CASE WHEN VM_店舗使用食材一覧_標準税率.新消費税区分開始日 <= @ShoriDateTo THEN VM_店舗使用食材一覧_標準税率.新消費税区分 ELSE VM_店舗使用食材一覧_標準税率.消費税区分 END) = 1
                           THEN CASE WHEN VM_店舗使用食材一覧_標準税率.新単価開始日 <= @ShoriDateTo
                                     THEN dbo.fn_金額計算_小数端数処理(VM_店舗使用食材一覧_標準税率.店舗新売価 / (1.0 + (@numWSStandardTaxRate * 0.01)), 3, 2)
                                     ELSE dbo.fn_金額計算_小数端数処理(VM_店舗使用食材一覧_標準税率.店舗旧売価 / (1.0 + (@numWSStandardTaxRate * 0.01)), 3, 2)
                                 END 
                           ELSE CASE WHEN VM_店舗使用食材一覧_標準税率.新単価開始日 <= @ShoriDateTo
                                     THEN VM_店舗使用食材一覧_標準税率.店舗新売価
                                     ELSE VM_店舗使用食材一覧_標準税率.店舗旧売価
                                 END 
                       END , 0) AS 税抜店舗単価_標準税率
			 
			 --軽減税率計上食材 の情報
			 , CASE WHEN IsNull(M_ｾﾝﾀｰﾌｨｰ.企業食材CD_軽減税率          , '') <> '' THEN M_ｾﾝﾀｰﾌｨｰ.企業食材CD_軽減税率           ELSE 'TEMP02' END AS 企業食材CD_軽減税率
			 , CASE WHEN IsNull(VM_店舗使用食材一覧_軽減税率.業者食材CD, '') <> '' THEN VM_店舗使用食材一覧_軽減税率.業者食材CD ELSE 'TEMP02' END AS 業者食材CD_軽減税率
			 , IsNull(CASE WHEN (CASE WHEN VM_店舗使用食材一覧_軽減税率.新消費税区分開始日 <= @ShoriDateTo THEN VM_店舗使用食材一覧_軽減税率.新消費税区分 ELSE VM_店舗使用食材一覧_軽減税率.消費税区分 END) = 1
                           THEN CASE WHEN VM_店舗使用食材一覧_軽減税率.新単価開始日 <= @ShoriDateTo
                                     THEN dbo.fn_金額計算_小数端数処理(VM_店舗使用食材一覧_軽減税率.店舗新売価 / (1.0 + (@numWSReducedTaxRate * 0.01)), 3, 2)
                                     ELSE dbo.fn_金額計算_小数端数処理(VM_店舗使用食材一覧_軽減税率.店舗旧売価 / (1.0 + (@numWSReducedTaxRate * 0.01)), 3, 2)
                                 END 
                           ELSE CASE WHEN VM_店舗使用食材一覧_軽減税率.新単価開始日 <= @ShoriDateTo
                                     THEN VM_店舗使用食材一覧_軽減税率.店舗新売価
                                     ELSE VM_店舗使用食材一覧_軽減税率.店舗旧売価
                                 END 
                       END , 0) AS 税抜店舗単価_軽減税率
			 
			 --非課税計上食材 の情報
			 , CASE WHEN IsNull(M_ｾﾝﾀｰﾌｨｰ.企業食材CD_非課税          , '') <> '' THEN M_ｾﾝﾀｰﾌｨｰ.企業食材CD_非課税           ELSE 'TEMP03' END AS 企業食材CD_非課税
			 , CASE WHEN IsNull(VM_店舗使用食材一覧_非課税.業者食材CD, '') <> '' THEN VM_店舗使用食材一覧_非課税.業者食材CD ELSE 'TEMP03' END AS 業者食材CD_非課税
			 , IsNull(CASE WHEN VM_店舗使用食材一覧_非課税.新単価開始日 <= @ShoriDateTo
                           THEN VM_店舗使用食材一覧_非課税.店舗新売価
                           ELSE VM_店舗使用食材一覧_非課税.店舗旧売価
                       END , 0) AS 税抜店舗単価_非課税

			 --食材割戻額（税率毎に区分）
			 , SUM(WS_割戻詳細.食材割戻額) AS 食材割戻額
			 , SUM(CASE WHEN (WS_割戻詳細.消費税区分 <> 2) AND (WS_割戻詳細.消費税率区分 = 1) THEN WS_割戻詳細.食材割戻額 ELSE 0 END) AS 食材割戻額_標準税率分
			 , SUM(CASE WHEN (WS_割戻詳細.消費税区分 <> 2) AND (WS_割戻詳細.消費税率区分 = 0) THEN WS_割戻詳細.食材割戻額 ELSE 0 END) AS 食材割戻額_軽減税率分
			 , SUM(CASE WHEN (WS_割戻詳細.消費税区分 = 2)                                     THEN WS_割戻詳細.食材割戻額 ELSE 0 END) AS 食材割戻額_非課税分

			 --仕入金額（税率毎に区分）
			 , SUM(WS_割戻詳細.仕入金額) AS 仕入金額
			 , SUM(CASE WHEN (WS_割戻詳細.消費税区分 <> 2) AND (WS_割戻詳細.消費税率区分 = 1) THEN WS_割戻詳細.仕入金額 ELSE 0 END) AS 仕入金額_標準税率分
			 , SUM(CASE WHEN (WS_割戻詳細.消費税区分 <> 2) AND (WS_割戻詳細.消費税率区分 = 0) THEN WS_割戻詳細.仕入金額 ELSE 0 END) AS 仕入金額_軽減税率分
			 , SUM(CASE WHEN (WS_割戻詳細.消費税区分 = 2)                                     THEN WS_割戻詳細.仕入金額 ELSE 0 END) AS 仕入金額_非課税分

		  FROM WS_割戻詳細 WITH(NOLOCK)
		  LEFT JOIN
			   M_ｾﾝﾀｰﾌｨｰ WITH(NOLOCK)
			ON M_ｾﾝﾀｰﾌｨｰ.企業CD   = WS_割戻詳細.企業CD
		   AND M_ｾﾝﾀｰﾌｨｰ.仕入先CD = WS_割戻詳細.仕入先CD
		  LEFT JOIN
			   M_仕入先営業所設定 WITH(NOLOCK)
			ON M_仕入先営業所設定.企業CD   = WS_割戻詳細.企業CD
		   AND M_仕入先営業所設定.仕入先CD = WS_割戻詳細.仕入先CD
		   AND M_仕入先営業所設定.店舗CD   = CASE WHEN @numMKihon_DenpyoOutputKbn = 1 THEN WS_割戻詳細.店舗CD ELSE @numMKihon_OutputTenpoCd END
		  LEFT JOIN
			   M_納品先部門関連付け WITH(NOLOCK)
			ON M_納品先部門関連付け.企業CD = WS_割戻詳細.企業CD
		   AND M_納品先部門関連付け.店舗CD = WS_割戻詳細.店舗CD
		   AND M_納品先部門関連付け.部門CD = WS_割戻詳細.部門CD
		  LEFT JOIN
			   M_納品先 WITH(NOLOCK)
			ON M_納品先.企業CD   = WS_割戻詳細.企業CD
		   AND M_納品先.納品先CD = M_納品先部門関連付け.納品先CD
		  LEFT JOIN
			   M_業者企業食材 AS M_業者企業食材_明細 WITH(NOLOCK)
			ON M_業者企業食材_明細.企業CD     = WS_割戻詳細.企業CD
		   AND M_業者企業食材_明細.業者CD     = WS_割戻詳細.仕入先CD
		   AND M_業者企業食材_明細.企業食材CD = WS_割戻詳細.企業食材CD
		   AND M_業者企業食材_明細.業者食材CD = WS_割戻詳細.業者食材CD
		  --企業食材CD_標準税率 のJOIN
		  LEFT JOIN
			   VM_店舗使用食材一覧 AS VM_店舗使用食材一覧_標準税率 WITH(NOLOCK)
			ON VM_店舗使用食材一覧_標準税率.企業CD      = WS_割戻詳細.企業CD
		   AND VM_店舗使用食材一覧_標準税率.仕入先CD    = WS_割戻詳細.仕入先CD
		   AND VM_店舗使用食材一覧_標準税率.店舗CD      = CASE WHEN @numMKihon_DenpyoOutputKbn = 1 THEN WS_割戻詳細.店舗CD ELSE @numMKihon_OutputTenpoCd END
		   AND VM_店舗使用食材一覧_標準税率.企業食材CD  = M_ｾﾝﾀｰﾌｨｰ.企業食材CD_標準税率
		   AND VM_店舗使用食材一覧_標準税率.開始日     <= @ShoriDateTo
		   AND VM_店舗使用食材一覧_標準税率.終了日     >= @ShoriDateTo
		  LEFT JOIN
			   M_企業食材 AS M_企業食材_標準税率 WITH(NOLOCK)
			ON M_企業食材_標準税率.企業CD     = WS_割戻詳細.企業CD
		   AND M_企業食材_標準税率.企業食材CD = M_ｾﾝﾀｰﾌｨｰ.企業食材CD_標準税率
		  LEFT JOIN
			   M_大分類 AS M_大分類_標準税率
			ON M_大分類_標準税率.企業CD   = WS_割戻詳細.企業CD
		   AND M_大分類_標準税率.大分類CD = M_企業食材_標準税率.大分類CD
		  --企業食材CD_軽減税率 のJOIN
		  LEFT JOIN
			   VM_店舗使用食材一覧 AS VM_店舗使用食材一覧_軽減税率 WITH(NOLOCK)
			ON VM_店舗使用食材一覧_軽減税率.企業CD      = WS_割戻詳細.企業CD
		   AND VM_店舗使用食材一覧_軽減税率.仕入先CD    = WS_割戻詳細.仕入先CD
		   AND VM_店舗使用食材一覧_軽減税率.店舗CD      = CASE WHEN @numMKihon_DenpyoOutputKbn = 1 THEN WS_割戻詳細.店舗CD ELSE @numMKihon_OutputTenpoCd END
		   AND VM_店舗使用食材一覧_軽減税率.企業食材CD  = M_ｾﾝﾀｰﾌｨｰ.企業食材CD_軽減税率
		   AND VM_店舗使用食材一覧_軽減税率.開始日     <= @ShoriDateTo
		   AND VM_店舗使用食材一覧_軽減税率.終了日     >= @ShoriDateTo
		  --企業食材CD_非課税 のJOIN
		  LEFT JOIN
			   VM_店舗使用食材一覧 AS VM_店舗使用食材一覧_非課税 WITH(NOLOCK)
			ON VM_店舗使用食材一覧_非課税.企業CD      = WS_割戻詳細.企業CD
		   AND VM_店舗使用食材一覧_非課税.仕入先CD    = WS_割戻詳細.仕入先CD
		   AND VM_店舗使用食材一覧_非課税.店舗CD      = CASE WHEN @numMKihon_DenpyoOutputKbn = 1 THEN WS_割戻詳細.店舗CD ELSE @numMKihon_OutputTenpoCd END
		   AND VM_店舗使用食材一覧_非課税.企業食材CD  = M_ｾﾝﾀｰﾌｨｰ.企業食材CD_非課税
		   AND VM_店舗使用食材一覧_非課税.開始日     <= @ShoriDateTo
		   AND VM_店舗使用食材一覧_非課税.終了日     >= @ShoriDateTo
		 WHERE WS_割戻詳細.作成日時         = @varCreateDateTime
		   AND WS_割戻詳細.AspitID          = @varAspitId
		   AND WS_割戻詳細.企業CD           = @KigyoCd
		   AND WS_割戻詳細.仕入先CD         = @ShiiresakiCd
		   AND (   @numMKihon_SpecialJyokenKbn = 0
				OR (    M_業者企業食材_明細.物流区分 = 1
					AND M_納品先.ｾﾝﾀｰﾌｨｰ対象ﾌﾗｸﾞ     = 1
				   )
			   )
		 GROUP BY
			   WS_割戻詳細.企業CD
			 , WS_割戻詳細.仕入先CD
			 , CASE WHEN @numMKihon_DenpyoOutputKbn = 1 THEN WS_割戻詳細.店舗CD ELSE @numMKihon_OutputTenpoCd END
			 , CASE WHEN @numMKihon_DenpyoOutputKbn = 1 THEN WS_割戻詳細.部門CD ELSE @numMKihon_OutputBumonCd END
			 , CASE WHEN WS_割戻詳細.センターフィー伝票番号 <> 0
			        THEN WS_割戻詳細.センターフィー伝票番号
					ELSE CASE WHEN @numMKihon_DenpyoOutputKbn = 1
					          THEN RIGHT('0000' + CONVERT(VARCHAR, [WS_割戻詳細].[店舗CD]), 4) + RIGHT('0000' + CONVERT(VARCHAR, [WS_割戻詳細].[部門CD]), 4)
							  ELSE 0
						 END
			   END
			 , ISNULL(M_仕入先営業所設定.営業所CD, 0)
			 , M_大分類_標準税率.科目CD
			 , WS_割戻詳細.ｾﾝﾀｰﾌｨｰ伝票番号
			 , M_ｾﾝﾀｰﾌｨｰ.企業食材CD_標準税率
			 , M_ｾﾝﾀｰﾌｨｰ.企業食材CD_軽減税率
			 , M_ｾﾝﾀｰﾌｨｰ.企業食材CD_非課税
			 , VM_店舗使用食材一覧_標準税率.業者食材CD
			 , VM_店舗使用食材一覧_標準税率.店舗旧売価
			 , VM_店舗使用食材一覧_標準税率.店舗新売価
			 , VM_店舗使用食材一覧_標準税率.新単価開始日
			 , VM_店舗使用食材一覧_標準税率.消費税区分
			 , VM_店舗使用食材一覧_標準税率.新消費税区分
			 , VM_店舗使用食材一覧_標準税率.新消費税区分開始日
			 , VM_店舗使用食材一覧_軽減税率.業者食材CD
			 , VM_店舗使用食材一覧_軽減税率.店舗旧売価
			 , VM_店舗使用食材一覧_軽減税率.店舗新売価
			 , VM_店舗使用食材一覧_軽減税率.新単価開始日
			 , VM_店舗使用食材一覧_軽減税率.消費税区分
			 , VM_店舗使用食材一覧_軽減税率.新消費税区分
			 , VM_店舗使用食材一覧_軽減税率.新消費税区分開始日
			 , VM_店舗使用食材一覧_非課税.業者食材CD
			 , VM_店舗使用食材一覧_非課税.店舗旧売価
			 , VM_店舗使用食材一覧_非課税.店舗新売価
			 , VM_店舗使用食材一覧_非課税.新単価開始日
			 , VM_店舗使用食材一覧_非課税.消費税区分
			 , VM_店舗使用食材一覧_非課税.新消費税区分
			 , VM_店舗使用食材一覧_非課税.新消費税区分開始日
	END

	/* カーソル読み込み */
	BEGIN
		OPEN CenterFeeDataList
		FETCH NEXT FROM CenterFeeDataList
		INTO @numWSKigyoCd
			,@numWSShiiresakiCd
			,@numWSTenpoCd
			,@numWSBumonCd
			,@numWSShiiresakiEigyoCd
			,@numWSKamokuCd
			,@numWSCenterFee
			,@varWSStandardTaxFood_KigyoShokuzaiCd
			,@varWSStandardTaxFood_GyoshaShokuzaiCd
			,@numWSStandardTaxFood_TenpoTanka
			,@varWSReducedTaxFood_KigyoShokuzaiCd
			,@varWSReducedTaxFood_GyoshaShokuzaiCd
			,@numWSReducedTaxFood_TenpoTanka
			,@varWSHikazeiFood_KigyoShokuzaiCd
			,@varWSHikazeiFood_GyoshaShokuzaiCd
			,@numWSHikazeiFood_TenpoTanka 
			,@numWSWarimodoshi
			,@numWSWarimodoshi_StandardTax
			,@numWSWarimodoshi_ReducedTax
			,@numWSWarimodoshi_Hikazei
			,@numWSShiireMoney
			,@numWSShiireMoney_StandardTax
			,@numWSShiireMoney_ReducedTax
			,@numWSShiireMoney_Hikazei

	END

    /* 割戻金額計算を実行 */
	WHILE @@FETCH_STATUS = 0
	BEGIN

		DECLARE @numWarimodoshi_StandardTax numeric
		DECLARE @numWarimodoshi_ReducedTax  numeric
		DECLARE @numWarimodoshi_Hikazei     numeric

		/* 割戻金額を税率毎に区分 */
		BEGIN
			IF @numMKihon_WariMoneyTaxKbn = 1
			BEGIN
				--（1:標準税率）割戻額を全て標準税率に計上
				SET @numWarimodoshi_StandardTax = @numWSWarimodoshi
				SET @numWarimodoshi_ReducedTax  = 0
				SET @numWarimodoshi_Hikazei     = 0
			END
			ELSE IF @numMKihon_WariMoneyTaxKbn = 2
			BEGIN
				--（2:税率毎の請求額で按分）
				SET @numWarimodoshi_StandardTax = dbo.fn_金額計算_整数端数処理((@numWSWarimodoshi * @numWSShiireMoney_StandardTax) / @numWSShiireMoney, 1, @numMKihon_WariMoneyShoriKbn)
				SET @numWarimodoshi_ReducedTax  = dbo.fn_金額計算_整数端数処理((@numWSWarimodoshi * @numWSShiireMoney_ReducedTax)  / @numWSShiireMoney, 1, @numMKihon_WariMoneyShoriKbn)
				SET @numWarimodoshi_Hikazei     = dbo.fn_金額計算_整数端数処理((@numWSWarimodoshi * @numWSShiireMoney_Hikazei)     / @numWSShiireMoney, 1, @numMKihon_WariMoneyShoriKbn)
				--仕入金額が最も大きい税率で端数処理をする
				IF @numWSShiireMoney_Hikazei < @numWSShiireMoney_ReducedTax AND @numWSShiireMoney_StandardTax < @numWSShiireMoney_ReducedTax
					SET @numWarimodoshi_ReducedTax = @numWSWarimodoshi - @numWarimodoshi_StandardTax - @numWarimodoshi_Hikazei --軽減税率が最大
				ELSE IF @numWSShiireMoney_Hikazei < @numWSShiireMoney_StandardTax AND @numWSShiireMoney_ReducedTax < @numWSShiireMoney_StandardTax
					SET @numWarimodoshi_StandardTax = @numWSWarimodoshi - @numWarimodoshi_ReducedTax - @numWarimodoshi_Hikazei --標準税率が最大
				ELSE
					SET @numWarimodoshi_Hikazei = @numWSWarimodoshi - @numWarimodoshi_StandardTax - @numWarimodoshi_ReducedTax --非課税が最大
			END
			ELSE
			BEGIN
				--（3:取引税率に準拠）取引税率毎の割戻額を利用
				SET @numWarimodoshi_StandardTax = @numWSWarimodoshi_StandardTax
				SET @numWarimodoshi_ReducedTax  = @numWSWarimodoshi_ReducedTax
				SET @numWarimodoshi_Hikazei     = @numWSWarimodoshi_Hikazei
			END
		END

		/* WS_割戻計算結果の登録 */
		BEGIN
		    INSERT INTO WS_割戻計算結果
			     ( 作成日時
                 , AspitID
                 , 企業CD
				 , 仕入先CD
				 , 月度
				 , 企業伝票番号
                 , 店舗CD
                 , 部門CD
                 , 割戻後金額
                 , 割戻後金額_軽減税率対象
                 , 割戻後金額_標準税率対象
                 , 割戻後金額_非課税対象
                 , 仕入金額
                 , 仕入金額_軽減税率対象
                 , 仕入金額_標準税率対象
                 , 仕入金額_非課税対象
                 , 割戻額
                 , 割戻額_軽減税率対象
                 , 割戻額_標準税率対象
                 , 割戻額_非課税対象
				 )
			SELECT @varCreateDateTime
				 , @varAspitId
				 , @numWSKigyoCd
				 , @numWSShiiresakiCd
                 , @ShoriYM
				 , @numWSCenterFee
				 , @numWSTenpoCd
				 , @numWSBumonCd
				 , @numWSShiireMoney - @numWSWarimodoshi
                 , @numWSShiireMoney_ReducedTax - @numWarimodoshi_ReducedTax
                 , @numWSShiireMoney_StandardTax - @numWarimodoshi_StandardTax
                 , @numWSShiireMoney_Hikazei - @numWarimodoshi_Hikazei
                 , @numWSShiireMoney
                 , @numWSShiireMoney_ReducedTax
                 , @numWSShiireMoney_StandardTax
                 , @numWSShiireMoney_Hikazei
                 , @numWSWarimodoshi
                 , @numWarimodoshi_ReducedTax
                 , @numWarimodoshi_StandardTax
                 , @numWarimodoshi_Hikazei
		END

		/* W_消費税計算_伝票単位MFの登録 */
		BEGIN
			DECLARE @intRowNum int
			SET @intRowNum = 0
			IF IsNull(@varWSStandardTaxFood_KigyoShokuzaiCd, '') <> ''
			BEGIN --標準税率分
				SET @intRowNum = @intRowNum + 1
				INSERT INTO W_消費税計算_伝票単位MF
					 ( 作成日時
					 , AspitID
					 , IN_伝票種類区分
					 , IN_企業CD
					 , IN_企業伝票番号
					 , IN_行番号
					 , IN_企業食材CD
					 , IN_業者食材CD
					 , IN_仕入数量
					 , IN_店舗単価
					 , IN_単価
					 , IN_消費税区分
					 , IN_消費税率区分
					 )
				SELECT @varCreateDateTime
					 , @varAspitId
					 , 3
					 , @numWSKigyoCd
					 , @numWSCenterFee
					 , @intRowNum
					 , @varWSStandardTaxFood_KigyoShokuzaiCd
					 , @varWSStandardTaxFood_GyoshaShokuzaiCd
					 , 1
					 , @numWSStandardTaxFood_TenpoTanka
					 , @numWarimodoshi_StandardTax
					 , 0 --外税
					 , 1 --標準税率

			END
			IF IsNull(@varWSReducedTaxFood_KigyoShokuzaiCd, '') <> ''
			BEGIN --軽減税率分
				SET @intRowNum = @intRowNum + 1
				INSERT INTO W_消費税計算_伝票単位MF
					 ( 作成日時
					 , AspitID
					 , IN_伝票種類区分
					 , IN_企業CD
					 , IN_企業伝票番号
					 , IN_行番号
					 , IN_企業食材CD
					 , IN_業者食材CD
					 , IN_仕入数量
					 , IN_店舗単価
					 , IN_単価
					 , IN_消費税区分
					 , IN_消費税率区分
					 )
				SELECT @varCreateDateTime
					 , @varAspitId
					 , 3
					 , @numWSKigyoCd
					 , @numWSCenterFee
					 , @intRowNum
					 , @varWSReducedTaxFood_KigyoShokuzaiCd
					 , @varWSReducedTaxFood_GyoshaShokuzaiCd
					 , 1
					 , @numWSReducedTaxFood_TenpoTanka
					 , @numWarimodoshi_ReducedTax
					 , 0 --外税
					 , 0 --軽減税率

			END
			IF IsNull(@varWSReducedTaxFood_KigyoShokuzaiCd, '') <> ''
			BEGIN --非課税分
				SET @intRowNum = @intRowNum + 1
				INSERT INTO W_消費税計算_伝票単位MF
					 ( 作成日時
					 , AspitID
					 , IN_伝票種類区分
					 , IN_企業CD
					 , IN_企業伝票番号
					 , IN_行番号
					 , IN_企業食材CD
					 , IN_業者食材CD
					 , IN_仕入数量
					 , IN_店舗単価
					 , IN_単価
					 , IN_消費税区分
					 , IN_消費税率区分
					 )
				SELECT @varCreateDateTime
					 , @varAspitId
					 , 3
					 , @numWSKigyoCd
					 , @numWSCenterFee
					 , @intRowNum
					 , @varWSHikazeiFood_KigyoShokuzaiCd
					 , @varWSHikazeiFood_GyoshaShokuzaiCd
					 , 1
					 , @numWSHikazeiFood_TenpoTanka
					 , @numWarimodoshi_Hikazei
					 , 2 --非課税
					 , 0 --軽減税率

			END
		END

		/* W_消費税計算_伝票単位HFの登録 */
		BEGIN
			INSERT INTO W_消費税計算_伝票単位HF
				 ( 作成日時
				 , AspitID
				 , IN_伝票種類区分
				 , IN_企業CD
				 , IN_企業伝票番号
				 , IN_店舗CD
				 , IN_部門CD
				 , IN_仕入先CD
				 , IN_仕入先営業所CD
				 , IN_科目CD
				 , IN_基準日
				 , IN_伝票区分
				 , IN_返品元年月
				 , IN_旧税率フラグ
				 , IN_M企業仕入先_締日
				 , IN_M企業仕入先_消費税端数桁数
				 , IN_M企業仕入先_消費税端数処理区分
				 , IN_M企業仕入先_合計端数桁数
				 , IN_M企業仕入先_合計端数処理区分
				 , IN_M企業仕入先_消費税計算方法切替月度
				 , IN_M企業仕入先_消費税計算方法区分
				 )
			SELECT @varCreateDateTime
				 , @varAspitId
				 , 3
				 , @numWSKigyoCd
				 , @numWSCenterFee
				 , @numWSTenpoCd
				 , @numWSBumonCd
				 , @numWSShiiresakiCd
				 , @numWSShiiresakiEigyoCd
				 , @numWSKamokuCd
				 , @ShoriDateTo
				 , 1
				 , LEFT(@ShoriDateTo, 7)
				 , 0
				 , 締日
				 , 消費税端数桁数
				 , 消費税端数処理区分
				 , 合計端数桁数
				 , 合計端数処理区分
				 , 消費税計算方法切替月度
				 , 消費税計算方法区分
			  FROM M_企業仕入先 WITH(NOLOCK)
			 WHERE 企業CD = @numWSKigyoCd
			   AND 仕入先CD = @numWSShiiresakiCd

		END

		--次データの読み込み
		FETCH NEXT FROM CenterFeeDataList
		INTO @numWSKigyoCd
			,@numWSShiiresakiCd
			,@numWSTenpoCd
			,@numWSBumonCd
			,@numWSShiiresakiEigyoCd
			,@numWSKamokuCd
			,@numWSCenterFee
			,@varWSStandardTaxFood_KigyoShokuzaiCd
			,@varWSStandardTaxFood_GyoshaShokuzaiCd
			,@numWSStandardTaxFood_TenpoTanka
			,@varWSReducedTaxFood_KigyoShokuzaiCd
			,@varWSReducedTaxFood_GyoshaShokuzaiCd
			,@numWSReducedTaxFood_TenpoTanka
			,@varWSHikazeiFood_KigyoShokuzaiCd
			,@varWSHikazeiFood_GyoshaShokuzaiCd
			,@numWSHikazeiFood_TenpoTanka 
			,@numWSWarimodoshi
			,@numWSWarimodoshi_StandardTax
			,@numWSWarimodoshi_ReducedTax
			,@numWSWarimodoshi_Hikazei
			,@numWSShiireMoney
			,@numWSShiireMoney_StandardTax
			,@numWSShiireMoney_ReducedTax
			,@numWSShiireMoney_Hikazei

	END

	CLOSE CenterFeeDataList
	DEALLOCATE CenterFeeDataList

	/* 金額、消費税計算共通処理の実行 */
	EXEC dbo.PW_消費税計算_伝票単位 @varCreateDateTime, @varAspitId

	/* 消費税計算結果をWS_割戻計算結果に読み込み */
	BEGIN
	    UPDATE WS_割戻計算結果
		   SET 割戻消費税              = W_消費税計算_伝票単位HF.OUT_伝票外税消費税金額 + W_消費税計算_伝票単位HF.OUT_伝票内税消費税金額
		     , 割戻消費税_軽減税率対象 = W_消費税計算_伝票単位HF.OUT_伝票外税消費税金額_軽減税率対象 + W_消費税計算_伝票単位HF.OUT_伝票内税消費税金額_軽減税率対象
			 , 割戻消費税_標準税率対象 = W_消費税計算_伝票単位HF.OUT_伝票外税消費税金額_標準税率対象 + W_消費税計算_伝票単位HF.OUT_伝票内税消費税金額_標準税率対象
		  FROM WS_割戻計算結果
		  LEFT JOIN
		       W_消費税計算_伝票単位HF
			ON W_消費税計算_伝票単位HF.作成日時 = WS_割戻計算結果.作成日時
		   AND W_消費税計算_伝票単位HF.AspitID = WS_割戻計算結果.AspitID
		   AND W_消費税計算_伝票単位HF.IN_伝票種類区分 = 3
		   AND W_消費税計算_伝票単位HF.IN_企業CD = WS_割戻計算結果.企業CD
		   AND W_消費税計算_伝票単位HF.IN_企業伝票番号 = WS_割戻計算結果.企業伝票番号
		 WHERE WS_割戻計算結果.作成日時 = @varCreateDateTime
           AND WS_割戻計算結果.AspitID = @varAspitId
	END


END


/***************************************************
    トランザクション開始
 ***************************************************/
BEGIN TRANSACTION


 /***************************************************
    センターフィー伝票のクリア
 ***************************************************/
BEGIN

	IF @CalculateKubun = 1
	BEGIN
		DECLARE ClearCenterFee CURSOR FOR
		SELECT
			センターフィー伝票番号
		FROM 
			S_割戻詳細 WITH(NOLOCK)
		WHERE 
			企業CD   = @KigyoCd
		AND 仕入先CD = @ShiiresakiCd
		AND 精算仕入日 BETWEEN @ShoriDateFrom AND @ShoriDateTo

		SET @intError = @@ERROR
		IF @intError <> 0
			GOTO Error_RollBack

		OPEN ClearCenterFee
		FETCH NEXT FROM ClearCenterFee
		INTO @numDenpyoNumber

		WHILE @@FETCH_STATUS = 0
		BEGIN
			/* ■S_仕入伝票MFのクリア■ */
			UPDATE
				S_仕入伝票MF
			SET
				 発注数量       = 0
				,出荷数量       = 0
				,仕入数量       = 0
				,店舗仕入単価   = 0
				,店舗仕入金額   = 0
				,仕入単価       = 0
				,仕入金額       = 0
				,税抜単価       = 0
				,店舗税抜単価   = 0
				,単価消費税     = 0
				,店舗単価消費税 = 0
			WHERE
				企業CD       = @KigyoCd
			AND 企業伝票番号 = @numDenpyoNumber

			SET @intError = @@ERROR
			IF @intError <> 0
				GOTO Error_RollBack

			/* ■S_仕入伝票HFのクリア■ */
			UPDATE
				S_仕入伝票HF
			SET
				 店舗伝票合計金額                    = 0
				,店舗伝票外税対象金額                = 0
				,店舗伝票外税消費税金額              = 0
				,伝票合計金額                        = 0
				,伝票外税対象金額                    = 0
				,伝票外税消費税金額                  = 0
				,店舗伝票外税対象金額_標準税率対象   = 0
				,店舗伝票外税対象金額_軽減税率対象   = 0
				,店舗伝票外税消費税金額_標準税率対象 = 0
				,店舗伝票外税消費税金額_軽減税率対象 = 0
				,伝票外税対象金額_標準税率対象       = 0
				,伝票外税対象金額_軽減税率対象       = 0
				,伝票外税消費税金額_標準税率対象     = 0
				,伝票外税消費税金額_軽減税率対象     = 0
			WHERE
				企業CD       = @KigyoCd
			AND 企業伝票番号 = @numDenpyoNumber

			SET @intError = @@ERROR
			IF @intError <> 0
				GOTO Error_RollBack

			/* ■S_仕入伝票ｻﾌﾞHFのクリア■ */
			UPDATE
				S_仕入伝票ｻﾌﾞHF
			SET
				 伝票内税消費税金額                  = 0
				,店舗伝票内税消費税金額              = 0
				,店舗伝票内税対象金額                = 0
				,店舗伝票内税対象金額_標準税率対象   = 0
				,店舗伝票内税対象金額_軽減税率対象   = 0
				,店舗伝票内税消費税金額_標準税率対象 = 0
				,店舗伝票内税消費税金額_軽減税率対象 = 0
				,伝票内税対象金額                    = 0
				,伝票内税対象金額_標準税率対象       = 0
				,伝票内税対象金額_軽減税率対象       = 0
				,伝票内税消費税金額_標準税率対象     = 0
				,伝票内税消費税金額_軽減税率対象     = 0
				,伝票非課税対象金額                  = 0
				,店舗伝票非課税対象金額              = 0
			WHERE
				企業CD       = @KigyoCd
			AND 企業伝票番号 = @numDenpyoNumber

			SET @intError = @@ERROR
			IF @intError <> 0
				GOTO Error_RollBack

			/* ■S_売上伝票MFのクリア■ */
			UPDATE
				S_売上伝票MF
			SET
				 発注数量       = 0
				,出荷数量       = 0
				,売上数量       = 0
				,店舗売上単価   = 0
				,店舗売上金額   = 0
				,売上単価       = 0
				,売上金額       = 0
				,税抜単価       = 0
				,店舗税抜単価   = 0
				,単価消費税     = 0
				,店舗単価消費税 = 0
			WHERE
				企業CD       = @KigyoCd
			AND 企業伝票番号 = @numDenpyoNumber

			SET @intError = @@ERROR
			IF @intError <> 0
				GOTO Error_RollBack

			/* ■S_売上伝票HFのクリア■ */
			UPDATE
				S_売上伝票HF
			SET
				 店舗伝票合計金額                    = 0
				,店舗伝票外税対象金額                = 0
				,店舗伝票外税消費税金額              = 0
				,伝票合計金額                        = 0
				,伝票外税対象金額                    = 0
				,伝票外税消費税金額                  = 0
				,店舗伝票外税対象金額_標準税率対象   = 0
				,店舗伝票外税対象金額_軽減税率対象   = 0
				,店舗伝票外税消費税金額_標準税率対象 = 0
				,店舗伝票外税消費税金額_軽減税率対象 = 0
				,伝票外税対象金額_標準税率対象       = 0
				,伝票外税対象金額_軽減税率対象       = 0
				,伝票外税消費税金額_標準税率対象     = 0
				,伝票外税消費税金額_軽減税率対象     = 0
			WHERE
				企業CD       = @KigyoCd
			AND 企業伝票番号 = @numDenpyoNumber

			SET @intError = @@ERROR
			IF @intError <> 0
				GOTO Error_RollBack

			/* ■S_売上伝票ｻﾌﾞHFのクリア■ */
			UPDATE
				S_売上伝票ｻﾌﾞHF
			SET
				 伝票内税消費税金額                  = 0
				,店舗伝票内税消費税金額              = 0
				,店舗伝票内税対象金額                = 0
				,店舗伝票内税対象金額_標準税率対象   = 0
				,店舗伝票内税対象金額_軽減税率対象   = 0
				,店舗伝票内税消費税金額_標準税率対象 = 0
				,店舗伝票内税消費税金額_軽減税率対象 = 0
				,伝票内税対象金額                    = 0
				,伝票内税対象金額_標準税率対象       = 0
				,伝票内税対象金額_軽減税率対象       = 0
				,伝票内税消費税金額_標準税率対象     = 0
				,伝票内税消費税金額_軽減税率対象     = 0
				,伝票非課税対象金額                  = 0
				,店舗伝票非課税対象金額              = 0
			WHERE
				企業CD       = @KigyoCd
			AND 企業伝票番号 = @numDenpyoNumber

			SET @intError = @@ERROR
			IF @intError <> 0
				GOTO Error_RollBack

			FETCH NEXT FROM ClearCenterFee
			INTO @numDenpyoNumber
		END

		CLOSE ClearCenterFee
		DEALLOCATE ClearCenterFee

	END

	/* 割戻情報を削除する */
	BEGIN
        DELETE
          FROM S_割戻詳細
         WHERE 企業CD = @KigyoCd
           AND 仕入先CD = @ShiiresakiCd
           AND 精算仕入日 BETWEEN @ShoriDateFrom AND @ShoriDateTo
        
        SET @intError = @@ERROR
        IF @intError <> 0
            GOTO Error_RollBack
        
        DELETE
          FROM S_割戻計算結果
         WHERE 企業CD = @KigyoCd
           AND 仕入先CD = @ShiiresakiCd
           AND 月度 = @ShoriYM
        
        SET @intError = @@ERROR
        IF @intError <> 0
            GOTO Error_RollBack
	END

END


/***************************************************
    S_割戻詳細 登録
 ***************************************************/
BEGIN

	INSERT INTO S_割戻詳細
		 ( 企業CD
         , 企業名称
         , 仕入先CD
         , 仕入先名称
         , 月度
         , 企業伝票番号
         , センターフィー伝票番号
         , 店舗CD
         , 店舗名称
         , 部門CD
         , 部門名称
         , 行番号
         , 企業食材CD
         , 企業食材名称
         , 業者食材CD
         , 業者食材名称
         , 大分類CD
         , 大分類名称
         , 仕入日
         , 精算仕入日
         , 仕入数量
         , 仕入単価
         , 仕入金額
         , 割戻後食材単価
         , 割戻後食材金額
         , 割戻単価
         , 食材割戻額
         , 消費税区分
         , 消費税率区分
         , ﾕｰｻﾞID
         , 更新日付
         )
	SELECT
		WS_割戻詳細.企業CD
	   ,M_企業.企業略称
	   ,WS_割戻詳細.仕入先CD
	   ,CASE WHEN @ProcMode = 2 THEN M_仕入先.仕入先略称 ELSE M_企業仕入先.仕入先略称 END
	   ,WS_割戻詳細.月度
	   ,WS_割戻詳細.企業伝票番号
	   ,WS_割戻詳細.センターフィー伝票番号
	   ,WS_割戻詳細.店舗CD
	   ,ISNULL(M_店舗.店舗名称, '')
	   ,WS_割戻詳細.部門CD
	   ,ISNULL(M_部門.部門名称, '')
	   ,WS_割戻詳細.行番号
	   ,WS_割戻詳細.企業食材CD
	   ,ISNULL(M_企業食材.企業食材名称, '')
	   ,WS_割戻詳細.業者食材CD
	   ,ISNULL(M_業者企業食材.業者食材名称, '')
	   ,WS_割戻詳細.大分類CD
	   ,ISNULL(M_大分類.大分類名称, '')
	   ,WS_割戻詳細.仕入日
	   ,WS_割戻詳細.精算仕入日
	   ,WS_割戻詳細.仕入数量
	   ,WS_割戻詳細.税抜仕入単価
	   ,WS_割戻詳細.仕入金額
	   ,WS_割戻詳細.割戻後食材単価
	   ,WS_割戻詳細.割戻後食材金額
	   ,WS_割戻詳細.割戻単価
	   ,WS_割戻詳細.食材割戻額
	   ,WS_割戻詳細.消費税区分
	   ,WS_割戻詳細.消費税率区分
	   ,WS_割戻詳細.ﾕｰｻﾞID
	   ,WS_割戻詳細.更新日付
	FROM
		WS_割戻詳細 WITH(NOLOCK)
	INNER JOIN
		M_企業 WITH(NOLOCK)
	ON
		M_企業.企業CD = WS_割戻詳細.企業CD
	INNER JOIN
		M_仕入先 WITH(NOLOCK)
	ON
		M_仕入先.仕入先CD = WS_割戻詳細.仕入先CD
	INNER JOIN
		M_企業仕入先 WITH(NOLOCK)
	ON
		M_企業仕入先.企業CD = WS_割戻詳細.企業CD
	AND M_企業仕入先.仕入先CD = WS_割戻詳細.仕入先CD
	LEFT JOIN
		M_店舗 WITH(NOLOCK)
	ON
		M_店舗.企業CD = WS_割戻詳細.企業CD
	AND M_店舗.店舗CD = WS_割戻詳細.店舗CD
	LEFT JOIN
		M_部門 WITH(NOLOCK)
	ON
		M_部門.企業CD = WS_割戻詳細.企業CD
	AND M_部門.店舗CD = WS_割戻詳細.店舗CD
	AND M_部門.部門CD = WS_割戻詳細.部門CD
	INNER JOIN
		M_企業食材 WITH(NOLOCK)
	ON
		M_企業食材.企業CD = WS_割戻詳細.企業CD
	AND M_企業食材.企業食材CD = WS_割戻詳細.企業食材CD
	INNER JOIN
		M_業者企業食材 WITH(NOLOCK)
	ON
		M_業者企業食材.企業CD = WS_割戻詳細.企業CD
	AND M_業者企業食材.業者CD = WS_割戻詳細.仕入先CD
	AND M_業者企業食材.企業食材CD = WS_割戻詳細.企業食材CD
	AND M_業者企業食材.業者食材CD = WS_割戻詳細.業者食材CD
	LEFT JOIN
		M_大分類 WITH(NOLOCK)
	ON
		M_大分類.企業CD = WS_割戻詳細.企業CD
	AND M_大分類.大分類CD = WS_割戻詳細.大分類CD
	WHERE
	    WS_割戻詳細.作成日時 = @varCreateDateTime
	AND WS_割戻詳細.AspitID = @varAspitId
	AND WS_割戻詳細.企業CD = @KigyoCd
	AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
	AND WS_割戻詳細.精算仕入日 BETWEEN @ShoriDateFrom AND @ShoriDateTo

	SET @intError = @@ERROR
	IF @intError <> 0
		GOTO Error_RollBack

END


/***************************************************
    S_割戻計算結果 登録
 ***************************************************/
BEGIN

    INSERT INTO S_割戻計算結果
         ( 企業CD
         , 仕入先CD
         , 月度
         , 企業伝票番号
         , 店舗CD
         , 部門CD
         , 割戻後金額
         , 割戻後金額_軽減税率対象
         , 割戻後金額_標準税率対象
         , 割戻後金額_非課税対象
         , 仕入金額
         , 仕入金額_軽減税率対象
         , 仕入金額_標準税率対象
         , 仕入金額_非課税対象
         , 割戻額
         , 割戻額_軽減税率対象
         , 割戻額_標準税率対象
         , 割戻額_非課税対象
		 , 割戻消費税
         , 割戻消費税_軽減税率対象
         , 割戻消費税_標準税率対象
         )
    SELECT 企業CD
         , 仕入先CD
         , 月度
         , 企業伝票番号
         , 店舗CD
         , 部門CD
         , 割戻後金額
         , 割戻後金額_軽減税率対象
         , 割戻後金額_標準税率対象
         , 割戻後金額_非課税対象
         , 仕入金額
         , 仕入金額_軽減税率対象
         , 仕入金額_標準税率対象
         , 仕入金額_非課税対象
         , 割戻額
         , 割戻額_軽減税率対象
         , 割戻額_標準税率対象
         , 割戻額_非課税対象
		 , 割戻消費税
         , 割戻消費税_軽減税率対象
         , 割戻消費税_標準税率対象
	  FROM WS_割戻計算結果
	 WHERE 作成日時 = @varCreateDateTime
       AND AspitID  = @varAspitId
	   AND 企業CD   = @KigyoCd
	   AND 仕入先CD = @ShiiresakiCd
	   AND 月度     = @ShoriYM

	SET @intError = @@ERROR
	IF @intError <> 0
		GOTO Error_RollBack

END


/***************************************************
    伝票データを登録（センターフィー伝票作成時のみ）
 ***************************************************/
IF @CalculateKubun = 1
BEGIN
    
	/* S_仕入伝票MFの作成 */
    BEGIN
	    MERGE INTO
		    S_仕入伝票MF AS TARGET_TABLE
		USING
		    (SELECT *
		       FROM W_消費税計算_伝票単位MF
		      WHERE 作成日時 = @varCreateDateTime
		        AND AspitID  = @varAspitId
		    ) AS SOURCE_TABLE
		ON SOURCE_TABLE.IN_伝票種類区分 = 3
		AND SOURCE_TABLE.IN_企業CD = TARGET_TABLE.企業CD
		AND SOURCE_TABLE.IN_企業伝票番号 = TARGET_TABLE.企業伝票番号
        AND SOURCE_TABLE.IN_行番号 = TARGET_TABLE.行番号
		WHEN MATCHED THEN
		    UPDATE 
		    SET 企業食材CD     = SOURCE_TABLE.IN_企業食材CD
              , 業者食材CD     = SOURCE_TABLE.IN_業者食材CD
              , 発注数量       = 0
              , 出荷数量       = SOURCE_TABLE.IN_仕入数量
              , 仕入数量       = SOURCE_TABLE.IN_仕入数量
              , 店舗仕入単価   = SOURCE_TABLE.IN_店舗単価
              , 店舗仕入金額   = SOURCE_TABLE.OUT_店舗仕入金額
              , 仕入単価       = SOURCE_TABLE.IN_単価
              , 仕入金額       = SOURCE_TABLE.OUT_仕入金額
              , 摘要CD         = 0
              , 摘要文言       = ''
              , ﾕｰｻﾞID         = @ExecuteUserId
              , 更新日付       = @varSystemDateTime
			  , 消費税区分     = SOURCE_TABLE.IN_消費税区分
			  , 消費税率区分   = SOURCE_TABLE.IN_消費税率区分
			  , 税抜単価       = SOURCE_TABLE.IN_単価
			  , 店舗税抜単価   = SOURCE_TABLE.IN_店舗単価
			  , 単価消費税     = SOURCE_TABLE.OUT_単価消費税
			  , 店舗単価消費税 = SOURCE_TABLE.OUT_店舗単価消費税
		WHEN NOT MATCHED THEN
		    INSERT
		      ( 企業CD
              , 企業伝票番号
              , 行番号
              , 企業食材CD
              , 業者食材CD
              , 発注数量
              , 出荷数量
              , 仕入数量
              , 店舗仕入単価
              , 店舗仕入金額
              , 仕入単価
              , 仕入金額
              , 摘要CD
              , 摘要文言
              , ﾕｰｻﾞID
              , 更新日付
			  , 消費税区分
			  , 消費税率区分
			  , 税抜単価
			  , 店舗税抜単価
			  , 単価消費税
			  , 店舗単価消費税
			  )
            VALUES
              ( SOURCE_TABLE.IN_企業CD
			  , SOURCE_TABLE.IN_企業伝票番号
			  , SOURCE_TABLE.IN_行番号
			  , SOURCE_TABLE.IN_企業食材CD
			  , SOURCE_TABLE.IN_業者食材CD
			  , 0
			  , SOURCE_TABLE.IN_仕入数量
			  , SOURCE_TABLE.IN_仕入数量
			  , SOURCE_TABLE.IN_店舗単価
			  , SOURCE_TABLE.OUT_店舗仕入金額
			  , SOURCE_TABLE.IN_単価
			  , SOURCE_TABLE.OUT_仕入金額
			  , 0
			  , ''
			  , @ExecuteUserId
			  , @varSystemDateTime
			  , SOURCE_TABLE.IN_消費税区分
			  , SOURCE_TABLE.IN_消費税率区分
			  , SOURCE_TABLE.IN_単価
			  , SOURCE_TABLE.IN_店舗単価
			  , SOURCE_TABLE.OUT_単価消費税
			  , SOURCE_TABLE.OUT_店舗単価消費税				
			  );

        SET @intError = @@ERROR
        IF @intError <> 0
            GOTO Error_RollBack

    END

	/* S_仕入伝票HFの作成 */
	BEGIN
	    MERGE INTO
		    S_仕入伝票HF AS TARGET_TABLE
		USING
		    (SELECT *
		       FROM W_消費税計算_伝票単位HF
		      WHERE 作成日時 = @varCreateDateTime
		        AND AspitID  = @varAspitId
		    ) AS SOURCE_TABLE
		ON SOURCE_TABLE.IN_伝票種類区分 = 3
		AND SOURCE_TABLE.IN_企業CD = TARGET_TABLE.企業CD
		AND SOURCE_TABLE.IN_企業伝票番号 = TARGET_TABLE.企業伝票番号
		WHEN MATCHED THEN
		    UPDATE 
		    SET 元企業伝票番号                      = 0
              , 仕入先伝票番号                      = 0
              , 店舗CD                              = SOURCE_TABLE.IN_店舗CD
              , 部門CD                              = SOURCE_TABLE.IN_部門CD
              , 仕入先CD                            = SOURCE_TABLE.IN_仕入先CD
              , 仕入先営業所CD                      = SOURCE_TABLE.IN_仕入先営業所CD
              , 科目CD                              = SOURCE_TABLE.IN_科目CD
              , 発注日                              = ''
              , 仕入日                              = SOURCE_TABLE.IN_基準日
              , 精算仕入日                          = SOURCE_TABLE.IN_基準日
              , 検品区分                            = 0
              , 伝票区分                            = SOURCE_TABLE.IN_伝票区分
              , 支払区分                            = 0
              , 店舗伝票合計金額                    = SOURCE_TABLE.OUT_店舗伝票合計金額
              , 店舗伝票外税対象金額                = SOURCE_TABLE.OUT_店舗伝票外税対象金額
              , 店舗伝票外税消費税金額              = SOURCE_TABLE.OUT_店舗伝票外税消費税金額
              , 伝票合計金額                        = SOURCE_TABLE.OUT_伝票合計金額
              , 伝票外税対象金額                    = SOURCE_TABLE.OUT_伝票外税対象金額
              , 伝票外税消費税金額                  = SOURCE_TABLE.OUT_伝票外税消費税金額
              , 検品日時                            = @varSystemDateTime
              , 更新ﾌﾗｸﾞ                            = 9
              , 伝票発行区分                        = 0
              , 備考                                = ''
              , 摘要設定                            = 0
              , ﾕｰｻﾞID                              = @ExecuteUserId
              , 更新日付                            = @varSystemDateTime
              , 返品元年月                          = SOURCE_TABLE.IN_返品元年月
              , 旧税率ﾌﾗｸﾞ                          = SOURCE_TABLE.OUT_旧税率フラグ
              , 店舗伝票外税対象金額_標準税率対象   = SOURCE_TABLE.OUT_店舗伝票外税対象金額_標準税率対象
              , 店舗伝票外税対象金額_軽減税率対象   = SOURCE_TABLE.OUT_店舗伝票外税対象金額_軽減税率対象
              , 店舗伝票外税消費税金額_標準税率対象 = SOURCE_TABLE.OUT_店舗伝票外税消費税金額_標準税率対象
              , 店舗伝票外税消費税金額_軽減税率対象 = SOURCE_TABLE.OUT_店舗伝票外税消費税金額_軽減税率対象
              , 伝票外税対象金額_標準税率対象       = SOURCE_TABLE.OUT_伝票外税対象金額_標準税率対象
              , 伝票外税対象金額_軽減税率対象       = SOURCE_TABLE.OUT_伝票外税対象金額_軽減税率対象
              , 伝票外税消費税金額_標準税率対象     = SOURCE_TABLE.OUT_伝票外税消費税金額_標準税率対象
              , 伝票外税消費税金額_軽減税率対象     = SOURCE_TABLE.OUT_伝票外税消費税金額_軽減税率対象		

		WHEN NOT MATCHED THEN
		    INSERT
		      ( 企業CD
              , 企業伝票番号
              , 元企業伝票番号
              , 仕入先伝票番号
              , 店舗CD
              , 部門CD
              , 仕入先CD
              , 仕入先営業所CD
              , 科目CD
              , 発注日
              , 仕入日
              , 精算仕入日
              , 検品区分
              , 伝票区分
              , 支払区分
              , 店舗伝票合計金額
              , 店舗伝票外税対象金額
              , 店舗伝票外税消費税金額
              , 伝票合計金額
              , 伝票外税対象金額
              , 伝票外税消費税金額
              , 検品日時
              , 更新ﾌﾗｸﾞ
              , 伝票発行区分
              , 備考
              , 摘要設定
              , ﾕｰｻﾞID
              , 更新日付
              , 返品元年月
              , 旧税率ﾌﾗｸﾞ
              , 店舗伝票外税対象金額_標準税率対象
              , 店舗伝票外税対象金額_軽減税率対象
              , 店舗伝票外税消費税金額_標準税率対象
              , 店舗伝票外税消費税金額_軽減税率対象
              , 伝票外税対象金額_標準税率対象
              , 伝票外税対象金額_軽減税率対象
              , 伝票外税消費税金額_標準税率対象
              , 伝票外税消費税金額_軽減税率対象
			  )
            VALUES
              ( SOURCE_TABLE.IN_企業CD
			  , SOURCE_TABLE.IN_企業伝票番号
			  , 0
			  , 0
			  , SOURCE_TABLE.IN_店舗CD
			  , SOURCE_TABLE.IN_部門CD
			  , SOURCE_TABLE.IN_仕入先CD
			  , SOURCE_TABLE.IN_仕入先営業所CD
			  , SOURCE_TABLE.IN_科目CD
			  , ''
			  , SOURCE_TABLE.IN_基準日
			  , SOURCE_TABLE.IN_基準日
			  , 0
			  , SOURCE_TABLE.IN_伝票区分
			  , 0
			  , SOURCE_TABLE.OUT_店舗伝票合計金額
			  , SOURCE_TABLE.OUT_店舗伝票外税対象金額
			  , SOURCE_TABLE.OUT_店舗伝票外税消費税金額
			  , SOURCE_TABLE.OUT_伝票合計金額
			  , SOURCE_TABLE.OUT_伝票外税対象金額
			  , SOURCE_TABLE.OUT_伝票外税消費税金額
			  , @varSystemDateTime
			  , 9
              , 0
              , ''
              , 0
              , @ExecuteUserId
              , @varSystemDateTime
			  , SOURCE_TABLE.IN_返品元年月
			  , SOURCE_TABLE.OUT_旧税率フラグ
			  , SOURCE_TABLE.OUT_店舗伝票外税対象金額_標準税率対象
              , SOURCE_TABLE.OUT_店舗伝票外税対象金額_軽減税率対象
              , SOURCE_TABLE.OUT_店舗伝票外税消費税金額_標準税率対象
              , SOURCE_TABLE.OUT_店舗伝票外税消費税金額_軽減税率対象
              , SOURCE_TABLE.OUT_伝票外税対象金額_標準税率対象
              , SOURCE_TABLE.OUT_伝票外税対象金額_軽減税率対象
              , SOURCE_TABLE.OUT_伝票外税消費税金額_標準税率対象
              , SOURCE_TABLE.OUT_伝票外税消費税金額_軽減税率対象			
			  );

        SET @intError = @@ERROR
        IF @intError <> 0
            GOTO Error_RollBack

    END

	/* S_仕入伝票ｻﾌﾞHFの作成 */
	BEGIN
	    MERGE INTO
		    S_仕入伝票ｻﾌﾞHF AS TARGET_TABLE
		USING
		    (SELECT *
		       FROM W_消費税計算_伝票単位HF
		      WHERE 作成日時 = @varCreateDateTime
		        AND AspitID  = @varAspitId
		    ) AS SOURCE_TABLE
		ON SOURCE_TABLE.IN_伝票種類区分 = 3
		AND SOURCE_TABLE.IN_企業CD = TARGET_TABLE.企業CD
		AND SOURCE_TABLE.IN_企業伝票番号 = TARGET_TABLE.企業伝票番号
		WHEN MATCHED THEN
		    UPDATE 
		    SET 配送ﾊﾟﾀｰﾝCD                         = 0
              , 消費税率                            = SOURCE_TABLE.OUT_消費税率
              , 伝票内税消費税金額                  = SOURCE_TABLE.OUT_伝票内税消費税金額
              , 店舗伝票内税消費税金額              = SOURCE_TABLE.OUT_店舗伝票内税消費税金額
              , ﾕｰｻﾞID                              = @ExecuteUserId
              , 更新日付                            = @varSystemDateTime
              , 消費税率_軽減                       = SOURCE_TABLE.OUT_消費税率_軽減
              , 店舗伝票内税対象金額                = SOURCE_TABLE.OUT_店舗伝票内税対象金額
              , 店舗伝票内税対象金額_標準税率対象   = SOURCE_TABLE.OUT_店舗伝票内税対象金額_標準税率対象
              , 店舗伝票内税対象金額_軽減税率対象   = SOURCE_TABLE.OUT_店舗伝票内税対象金額_軽減税率対象
              , 店舗伝票内税消費税金額_標準税率対象 = SOURCE_TABLE.OUT_店舗伝票内税消費税金額_標準税率対象
              , 店舗伝票内税消費税金額_軽減税率対象 = SOURCE_TABLE.OUT_店舗伝票内税消費税金額_軽減税率対象
              , 伝票内税対象金額                    = SOURCE_TABLE.OUT_伝票内税対象金額
              , 伝票内税対象金額_標準税率対象       = SOURCE_TABLE.OUT_伝票内税対象金額_標準税率対象
              , 伝票内税対象金額_軽減税率対象       = SOURCE_TABLE.OUT_伝票内税対象金額_軽減税率対象
              , 伝票内税消費税金額_標準税率対象     = SOURCE_TABLE.OUT_伝票内税消費税金額_標準税率対象
              , 伝票内税消費税金額_軽減税率対象     = SOURCE_TABLE.OUT_伝票内税消費税金額_軽減税率対象
              , 伝票非課税対象金額                  = SOURCE_TABLE.OUT_伝票非課税対象金額
              , 店舗伝票非課税対象金額              = SOURCE_TABLE.OUT_店舗伝票非課税対象金額			

		WHEN NOT MATCHED THEN
		    INSERT
		      ( 企業CD
              , 企業伝票番号
              , 配送ﾊﾟﾀｰﾝCD
              , 消費税率
              , 伝票内税消費税金額
              , 店舗伝票内税消費税金額
              , ﾕｰｻﾞID
              , 更新日付
              , 消費税率_軽減
              , 店舗伝票内税対象金額
              , 店舗伝票内税対象金額_標準税率対象
              , 店舗伝票内税対象金額_軽減税率対象
              , 店舗伝票内税消費税金額_標準税率対象
              , 店舗伝票内税消費税金額_軽減税率対象
              , 伝票内税対象金額
              , 伝票内税対象金額_標準税率対象
              , 伝票内税対象金額_軽減税率対象
              , 伝票内税消費税金額_標準税率対象
              , 伝票内税消費税金額_軽減税率対象
              , 伝票非課税対象金額
              , 店舗伝票非課税対象金額
			  )
            VALUES
              ( SOURCE_TABLE.IN_企業CD
			  , SOURCE_TABLE.IN_企業伝票番号
			  , 0
			  , SOURCE_TABLE.OUT_消費税率
			  , SOURCE_TABLE.OUT_伝票内税消費税金額
			  , SOURCE_TABLE.OUT_店舗伝票内税消費税金額
			  , @ExecuteUserId
              , @varSystemDateTime
			  , SOURCE_TABLE.OUT_消費税率_軽減
              , SOURCE_TABLE.OUT_店舗伝票内税対象金額
              , SOURCE_TABLE.OUT_店舗伝票内税対象金額_標準税率対象
              , SOURCE_TABLE.OUT_店舗伝票内税対象金額_軽減税率対象
              , SOURCE_TABLE.OUT_店舗伝票内税消費税金額_標準税率対象
              , SOURCE_TABLE.OUT_店舗伝票内税消費税金額_軽減税率対象
              , SOURCE_TABLE.OUT_伝票内税対象金額
              , SOURCE_TABLE.OUT_伝票内税対象金額_標準税率対象
              , SOURCE_TABLE.OUT_伝票内税対象金額_軽減税率対象
              , SOURCE_TABLE.OUT_伝票内税消費税金額_標準税率対象
              , SOURCE_TABLE.OUT_伝票内税消費税金額_軽減税率対象
              , SOURCE_TABLE.OUT_伝票非課税対象金額
              , SOURCE_TABLE.OUT_店舗伝票非課税対象金額			
			  );

        SET @intError = @@ERROR
        IF @intError <> 0
            GOTO Error_RollBack

    END

    /* S_売上伝票MFの作成 */
    BEGIN
	    MERGE INTO
		    S_売上伝票MF AS TARGET_TABLE
		USING
		    (SELECT *
		       FROM W_消費税計算_伝票単位MF
		      WHERE 作成日時 = @varCreateDateTime
		        AND AspitID  = @varAspitId
		    ) AS SOURCE_TABLE
		ON SOURCE_TABLE.IN_伝票種類区分 = 3
		AND SOURCE_TABLE.IN_企業CD = TARGET_TABLE.企業CD
		AND SOURCE_TABLE.IN_企業伝票番号 = TARGET_TABLE.企業伝票番号
        AND SOURCE_TABLE.IN_行番号 = TARGET_TABLE.行番号
		WHEN MATCHED THEN
		    UPDATE 
		    SET 企業食材CD     = SOURCE_TABLE.IN_企業食材CD
              , 業者食材CD     = SOURCE_TABLE.IN_業者食材CD
              , 発注数量       = 0
              , 出荷数量       = SOURCE_TABLE.IN_仕入数量
              , 売上数量       = SOURCE_TABLE.IN_仕入数量
              , 店舗売上単価   = SOURCE_TABLE.IN_店舗単価
              , 店舗売上金額   = SOURCE_TABLE.OUT_店舗仕入金額
              , 売上単価       = SOURCE_TABLE.IN_単価
              , 売上金額       = SOURCE_TABLE.OUT_仕入金額
              , 摘要CD         = 0
              , 摘要文言       = ''
              , ﾕｰｻﾞID         = @ExecuteUserId
              , 更新日付       = @varSystemDateTime
			  , 消費税区分     = SOURCE_TABLE.IN_消費税区分
			  , 消費税率区分   = SOURCE_TABLE.IN_消費税率区分
			  , 税抜単価       = SOURCE_TABLE.IN_単価
			  , 店舗税抜単価   = SOURCE_TABLE.IN_店舗単価
			  , 単価消費税     = SOURCE_TABLE.OUT_単価消費税
			  , 店舗単価消費税 = SOURCE_TABLE.OUT_店舗単価消費税
		WHEN NOT MATCHED THEN
		    INSERT
		      ( 企業CD
              , 企業伝票番号
              , 行番号
              , 企業食材CD
              , 業者食材CD
              , 発注数量
              , 出荷数量
              , 売上数量
              , 店舗売上単価
              , 店舗売上金額
              , 売上単価
              , 売上金額
              , 摘要CD
              , 摘要文言
              , ﾕｰｻﾞID
              , 更新日付
			  , 消費税区分
			  , 消費税率区分
			  , 税抜単価
			  , 店舗税抜単価
			  , 単価消費税
			  , 店舗単価消費税
			  )
            VALUES
              ( SOURCE_TABLE.IN_企業CD
			  , SOURCE_TABLE.IN_企業伝票番号
			  , SOURCE_TABLE.IN_行番号
			  , SOURCE_TABLE.IN_企業食材CD
			  , SOURCE_TABLE.IN_業者食材CD
			  , 0
			  , SOURCE_TABLE.IN_仕入数量
			  , SOURCE_TABLE.IN_仕入数量
			  , SOURCE_TABLE.IN_店舗単価
			  , SOURCE_TABLE.OUT_店舗仕入金額
			  , SOURCE_TABLE.IN_単価
			  , SOURCE_TABLE.OUT_仕入金額
			  , 0
			  , ''
			  , @ExecuteUserId
			  , @varSystemDateTime
			  , SOURCE_TABLE.IN_消費税区分
			  , SOURCE_TABLE.IN_消費税率区分
			  , SOURCE_TABLE.IN_単価
			  , SOURCE_TABLE.IN_店舗単価
			  , SOURCE_TABLE.OUT_単価消費税
			  , SOURCE_TABLE.OUT_店舗単価消費税				
			  );

        SET @intError = @@ERROR
        IF @intError <> 0
            GOTO Error_RollBack

    END
	
    /* S_売上伝票HFの作成 */
	BEGIN
	    MERGE INTO
		    S_売上伝票HF AS TARGET_TABLE
		USING
		    (SELECT *
		       FROM W_消費税計算_伝票単位HF
		      WHERE 作成日時 = @varCreateDateTime
		        AND AspitID  = @varAspitId
		    ) AS SOURCE_TABLE
		ON SOURCE_TABLE.IN_伝票種類区分 = 3
		AND SOURCE_TABLE.IN_企業CD = TARGET_TABLE.企業CD
		AND SOURCE_TABLE.IN_企業伝票番号 = TARGET_TABLE.企業伝票番号
		WHEN MATCHED THEN
		    UPDATE 
		    SET 元企業伝票番号                      = 0
              , 仕入先企業伝票番号                  = 0
              , 店舗CD                              = SOURCE_TABLE.IN_店舗CD
              , 部門CD                              = SOURCE_TABLE.IN_部門CD
              , 仕入先CD                            = SOURCE_TABLE.IN_仕入先CD
              , 仕入先営業所CD                      = SOURCE_TABLE.IN_仕入先営業所CD
              , 科目CD                              = SOURCE_TABLE.IN_科目CD
              , 発注日                              = ''
              , 出荷日                              = SOURCE_TABLE.IN_基準日
              , 売上日                              = SOURCE_TABLE.IN_基準日
              , 検品区分                            = 0
              , 伝票区分                            = SOURCE_TABLE.IN_伝票区分
              , 支払区分                            = 0
              , 店舗伝票合計金額                    = SOURCE_TABLE.OUT_店舗伝票合計金額
              , 店舗伝票外税対象金額                = SOURCE_TABLE.OUT_店舗伝票外税対象金額
              , 店舗伝票外税消費税金額              = SOURCE_TABLE.OUT_店舗伝票外税消費税金額
              , 伝票合計金額                        = SOURCE_TABLE.OUT_伝票合計金額
              , 伝票外税対象金額                    = SOURCE_TABLE.OUT_伝票外税対象金額
              , 伝票外税消費税金額                  = SOURCE_TABLE.OUT_伝票外税消費税金額
              , 確定日時                            = @varSystemDateTime
              , 伝票発行区分                        = 1
              , 更新ﾌﾗｸﾞ                            = 9
              , 備考                                = ''
              , 摘要設定                            = 0
              , ﾕｰｻﾞID                              = @ExecuteUserId
              , 更新日付                            = @varSystemDateTime
              , 返品元年月                          = SOURCE_TABLE.IN_返品元年月
              , 旧税率ﾌﾗｸﾞ                          = SOURCE_TABLE.OUT_旧税率フラグ
              , 店舗伝票外税対象金額_標準税率対象   = SOURCE_TABLE.OUT_店舗伝票外税対象金額_標準税率対象
              , 店舗伝票外税対象金額_軽減税率対象   = SOURCE_TABLE.OUT_店舗伝票外税対象金額_軽減税率対象
              , 店舗伝票外税消費税金額_標準税率対象 = SOURCE_TABLE.OUT_店舗伝票外税消費税金額_標準税率対象
              , 店舗伝票外税消費税金額_軽減税率対象 = SOURCE_TABLE.OUT_店舗伝票外税消費税金額_軽減税率対象
              , 伝票外税対象金額_標準税率対象       = SOURCE_TABLE.OUT_伝票外税対象金額_標準税率対象
              , 伝票外税対象金額_軽減税率対象       = SOURCE_TABLE.OUT_伝票外税対象金額_軽減税率対象
              , 伝票外税消費税金額_標準税率対象     = SOURCE_TABLE.OUT_伝票外税消費税金額_標準税率対象
              , 伝票外税消費税金額_軽減税率対象     = SOURCE_TABLE.OUT_伝票外税消費税金額_軽減税率対象		

		WHEN NOT MATCHED THEN
		    INSERT
		      ( 企業CD
              , 企業伝票番号
              , 元企業伝票番号
              , 仕入先企業伝票番号
              , 店舗CD
              , 部門CD
              , 仕入先CD
              , 仕入先営業所CD
              , 科目CD
              , 発注日
              , 出荷日
              , 売上日
              , 検品区分
              , 伝票区分
              , 支払区分
              , 店舗伝票合計金額
              , 店舗伝票外税対象金額
              , 店舗伝票外税消費税金額
              , 伝票合計金額
              , 伝票外税対象金額
              , 伝票外税消費税金額
              , 確定日時
              , 伝票発行区分
              , 更新ﾌﾗｸﾞ
              , 備考
              , 摘要設定
              , ﾕｰｻﾞID
              , 更新日付
              , 返品元年月
              , 旧税率ﾌﾗｸﾞ
              , 店舗伝票外税対象金額_標準税率対象
              , 店舗伝票外税対象金額_軽減税率対象
              , 店舗伝票外税消費税金額_標準税率対象
              , 店舗伝票外税消費税金額_軽減税率対象
              , 伝票外税対象金額_標準税率対象
              , 伝票外税対象金額_軽減税率対象
              , 伝票外税消費税金額_標準税率対象
              , 伝票外税消費税金額_軽減税率対象
			  )
            VALUES
              ( SOURCE_TABLE.IN_企業CD
			  , SOURCE_TABLE.IN_企業伝票番号
			  , 0
			  , 0
			  , SOURCE_TABLE.IN_店舗CD
			  , SOURCE_TABLE.IN_部門CD
			  , SOURCE_TABLE.IN_仕入先CD
			  , SOURCE_TABLE.IN_仕入先営業所CD
			  , SOURCE_TABLE.IN_科目CD
			  , ''
			  , SOURCE_TABLE.IN_基準日
			  , SOURCE_TABLE.IN_基準日
			  , 0
			  , SOURCE_TABLE.IN_伝票区分
			  , 0
			  , SOURCE_TABLE.OUT_店舗伝票合計金額
			  , SOURCE_TABLE.OUT_店舗伝票外税対象金額
			  , SOURCE_TABLE.OUT_店舗伝票外税消費税金額
			  , SOURCE_TABLE.OUT_伝票合計金額
			  , SOURCE_TABLE.OUT_伝票外税対象金額
			  , SOURCE_TABLE.OUT_伝票外税消費税金額
			  , @varSystemDateTime
              , 1
			  , 9
              , ''
              , 0
              , @ExecuteUserId
              , @varSystemDateTime
			  , SOURCE_TABLE.IN_返品元年月
			  , SOURCE_TABLE.OUT_旧税率フラグ
			  , SOURCE_TABLE.OUT_店舗伝票外税対象金額_標準税率対象
              , SOURCE_TABLE.OUT_店舗伝票外税対象金額_軽減税率対象
              , SOURCE_TABLE.OUT_店舗伝票外税消費税金額_標準税率対象
              , SOURCE_TABLE.OUT_店舗伝票外税消費税金額_軽減税率対象
              , SOURCE_TABLE.OUT_伝票外税対象金額_標準税率対象
              , SOURCE_TABLE.OUT_伝票外税対象金額_軽減税率対象
              , SOURCE_TABLE.OUT_伝票外税消費税金額_標準税率対象
              , SOURCE_TABLE.OUT_伝票外税消費税金額_軽減税率対象			
			  );

        SET @intError = @@ERROR
        IF @intError <> 0
            GOTO Error_RollBack

    END

    /* S_売上伝票ｻﾌﾞHFの作成 */
	BEGIN
	    MERGE INTO
		    S_売上伝票ｻﾌﾞHF AS TARGET_TABLE
		USING
		    (SELECT *
		       FROM W_消費税計算_伝票単位HF
		      WHERE 作成日時 = @varCreateDateTime
		        AND AspitID  = @varAspitId
		    ) AS SOURCE_TABLE
		ON SOURCE_TABLE.IN_伝票種類区分 = 3
		AND SOURCE_TABLE.IN_企業CD = TARGET_TABLE.企業CD
		AND SOURCE_TABLE.IN_企業伝票番号 = TARGET_TABLE.企業伝票番号
		WHEN MATCHED THEN
		    UPDATE 
		    SET 配送ﾊﾟﾀｰﾝCD                         = 0
              , 消費税率                            = SOURCE_TABLE.OUT_消費税率
			  , ﾋﾟｯｷﾝｸﾞ日                           = ''
              , 伝票内税消費税金額                  = SOURCE_TABLE.OUT_伝票内税消費税金額
              , 店舗伝票内税消費税金額              = SOURCE_TABLE.OUT_店舗伝票内税消費税金額
              , ﾕｰｻﾞID                              = @ExecuteUserId
              , 更新日付                            = @varSystemDateTime
              , 消費税率_軽減                       = SOURCE_TABLE.OUT_消費税率_軽減
              , 店舗伝票内税対象金額                = SOURCE_TABLE.OUT_店舗伝票内税対象金額
              , 店舗伝票内税対象金額_標準税率対象   = SOURCE_TABLE.OUT_店舗伝票内税対象金額_標準税率対象
              , 店舗伝票内税対象金額_軽減税率対象   = SOURCE_TABLE.OUT_店舗伝票内税対象金額_軽減税率対象
              , 店舗伝票内税消費税金額_標準税率対象 = SOURCE_TABLE.OUT_店舗伝票内税消費税金額_標準税率対象
              , 店舗伝票内税消費税金額_軽減税率対象 = SOURCE_TABLE.OUT_店舗伝票内税消費税金額_軽減税率対象
              , 伝票内税対象金額                    = SOURCE_TABLE.OUT_伝票内税対象金額
              , 伝票内税対象金額_標準税率対象       = SOURCE_TABLE.OUT_伝票内税対象金額_標準税率対象
              , 伝票内税対象金額_軽減税率対象       = SOURCE_TABLE.OUT_伝票内税対象金額_軽減税率対象
              , 伝票内税消費税金額_標準税率対象     = SOURCE_TABLE.OUT_伝票内税消費税金額_標準税率対象
              , 伝票内税消費税金額_軽減税率対象     = SOURCE_TABLE.OUT_伝票内税消費税金額_軽減税率対象
              , 伝票非課税対象金額                  = SOURCE_TABLE.OUT_伝票非課税対象金額
              , 店舗伝票非課税対象金額              = SOURCE_TABLE.OUT_店舗伝票非課税対象金額			

		WHEN NOT MATCHED THEN
		    INSERT
		      ( 企業CD
              , 企業伝票番号
              , 配送ﾊﾟﾀｰﾝCD
              , 消費税率
			  , ﾋﾟｯｷﾝｸﾞ日
              , 伝票内税消費税金額
              , 店舗伝票内税消費税金額
              , ﾕｰｻﾞID
              , 更新日付
              , 消費税率_軽減
              , 店舗伝票内税対象金額
              , 店舗伝票内税対象金額_標準税率対象
              , 店舗伝票内税対象金額_軽減税率対象
              , 店舗伝票内税消費税金額_標準税率対象
              , 店舗伝票内税消費税金額_軽減税率対象
              , 伝票内税対象金額
              , 伝票内税対象金額_標準税率対象
              , 伝票内税対象金額_軽減税率対象
              , 伝票内税消費税金額_標準税率対象
              , 伝票内税消費税金額_軽減税率対象
              , 伝票非課税対象金額
              , 店舗伝票非課税対象金額
			  )
            VALUES
              ( SOURCE_TABLE.IN_企業CD
			  , SOURCE_TABLE.IN_企業伝票番号
			  , 0
			  , SOURCE_TABLE.OUT_消費税率
			  , ''
			  , SOURCE_TABLE.OUT_伝票内税消費税金額
			  , SOURCE_TABLE.OUT_店舗伝票内税消費税金額
			  , @ExecuteUserId
              , @varSystemDateTime
			  , SOURCE_TABLE.OUT_消費税率_軽減
              , SOURCE_TABLE.OUT_店舗伝票内税対象金額
              , SOURCE_TABLE.OUT_店舗伝票内税対象金額_標準税率対象
              , SOURCE_TABLE.OUT_店舗伝票内税対象金額_軽減税率対象
              , SOURCE_TABLE.OUT_店舗伝票内税消費税金額_標準税率対象
              , SOURCE_TABLE.OUT_店舗伝票内税消費税金額_軽減税率対象
              , SOURCE_TABLE.OUT_伝票内税対象金額
              , SOURCE_TABLE.OUT_伝票内税対象金額_標準税率対象
              , SOURCE_TABLE.OUT_伝票内税対象金額_軽減税率対象
              , SOURCE_TABLE.OUT_伝票内税消費税金額_標準税率対象
              , SOURCE_TABLE.OUT_伝票内税消費税金額_軽減税率対象
              , SOURCE_TABLE.OUT_伝票非課税対象金額
              , SOURCE_TABLE.OUT_店舗伝票非課税対象金額			
			  );

        SET @intError = @@ERROR
        IF @intError <> 0
            GOTO Error_RollBack

    END

	/* S_ｾﾝﾀｰﾌｨｰ伝票の作成 */
	BEGIN
	    MERGE INTO
		    S_ｾﾝﾀｰﾌｨｰ伝票 AS TARGET_TABLE
		USING
		    (SELECT *
		       FROM W_消費税計算_伝票単位HF
		      WHERE 作成日時 = @varCreateDateTime
		        AND AspitID  = @varAspitId
		    ) AS SOURCE_TABLE
		ON SOURCE_TABLE.IN_伝票種類区分 = 3
		AND SOURCE_TABLE.IN_企業CD = TARGET_TABLE.企業CD
		AND SOURCE_TABLE.IN_企業伝票番号 = TARGET_TABLE.企業伝票番号
		WHEN MATCHED THEN
		    UPDATE 
		    SET 年月     = @ShoriYM
              , 仕入先CD = SOURCE_TABLE.IN_仕入先CD
              , ﾕｰｻﾞID   = @ExecuteUserId
			  , 更新日付 = @varSystemDateTime		

		WHEN NOT MATCHED THEN
		    INSERT
		      ( 企業CD
              , 企業伝票番号
              , 年月
              , 仕入先CD
              , ﾕｰｻﾞID
			  , 更新日付
			  )
            VALUES
              ( SOURCE_TABLE.IN_企業CD
			  , SOURCE_TABLE.IN_企業伝票番号
			  , @ShoriYM
			  , SOURCE_TABLE.IN_仕入先CD
			  , @ExecuteUserId
              , @varSystemDateTime		
			  );

        SET @intError = @@ERROR
        IF @intError <> 0
            GOTO Error_RollBack

    END

END


/***************************************************
    S_割戻計算履歴の登録
 ***************************************************/
BEGIN
    INSERT INTO S_割戻計算履歴
         ( 計算日時
         , 企業CD
         , 仕入先CD
         , 大分類CD
         , 企業食材CD
         , 業者食材CD
         , 月度
         , 開始日
         , 終了日
         , 割戻適用レベル
         , 価格設定
         , 価格
         , 割戻単価桁数
         , 割戻単価端数処理
         , 割戻金額計算単位
         , 割戻金額端数処理
         , ﾕｰｻﾞID
         , 更新日付
         )
    SELECT @varSystemDateTime
         , @KigyoCd
         , @ShiiresakiCd
         , 大分類CD
         , 企業食材CD
         , 業者食材CD
         , @ShoriYM
         , @ShoriDateFrom
         , @ShoriDateTo
         , 割戻適用レベル
         , 価格設定
         , 価格
         , 割戻単価桁数
         , 割戻単価端数処理
         , 割戻金額計算単位
         , 割戻金額端数処理
         , @ExecuteUserId
         , @varSystemDateTime
      FROM WS_割戻詳細 WITH(NOLOCK)
     WHERE WS_割戻詳細.企業CD   = @KigyoCd
       AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
       AND WS_割戻詳細.作成日時 = @varCreateDateTime
       AND WS_割戻詳細.AspitID  = @varAspitId
     GROUP BY
           大分類CD
         , 企業食材CD
         , 業者食材CD
         , 割戻適用レベル
         , 価格設定
         , 価格
         , 割戻単価桁数
         , 割戻単価端数処理
         , 割戻金額計算単位
         , 割戻金額端数処理
    
    SET @intError = @@ERROR
    IF @intError <> 0
        GOTO Error_RollBack
    
END


/***************************************************
    コミット⇒処理正常終了
 ***************************************************/
COMMIT TRANSACTION
RETURN 0

/***************************************************
    エラー時処理（ロールバックあり）
 ***************************************************/
Error_RollBack:
	/* ロールバック */
	ROLLBACK TRANSACTION
	RETURN @intError
	
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO