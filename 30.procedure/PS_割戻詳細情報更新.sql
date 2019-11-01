if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PS_割戻詳細情報更新]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PS_割戻詳細情報更新]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO



CREATE PROCEDURE PS_割戻詳細情報更新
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
 *  オブジェクト: [PS_割戻詳細情報更新]
 *  機能概要    : 割戻詳細情報の更新
 *  引数        : @KigyoCd            : 企業CD
 *              : @ShiiresakiCd       : 仕入先CD
 *              : @ShoriYM            : 処理月度
 *              : @ShoriDateFrom      : 期間From
 *              : @ShoriDataTo        : 期間To
 *              : @ExecuteUserId      : 実行ﾕｰｻﾞID
 *  戻り値      : エラーコード（正常時０）
 *  備考        : 参照：PS_割戻詳細情報更新.sql
 *  更新履歴    : Rev 18.1.19  新規作成 by 松尾
 *              : Rev 19.9.21  No.18_015 軽減税率対応(s-57) by 土井
 ************************************************************************/

SET NoCount ON

/*------------------*/
/*		定義		*/
/*------------------*/

/* ワークテーブル識別用 */
DECLARE @varCreateDateTime  varchar(19)     /* 作成日時 */
DECLARE @varAspitId  nvarchar(60)     /* AspitID */

/* 実行チェック用 */
DECLARE @intChkNum          int             /* 存在チェック用 */
DECLARE @varChkDate_1       varchar(19)     /* 更新日付比較用 */
DECLARE @varChkDate_2       varchar(19)     /* 更新日付比較用 */

DECLARE @varSystemDateTime  varchar(19)     /* 更新日付 */
SET     @varSystemDateTime  = CONVERT(varchar, GETDATE(), 111) + ' ' + CONVERT(varchar, GETDATE(), 108)

DECLARE @intError           int             /* エラーコード */
DECLARE @intNumOfWS         int             /* 登録したWS_割戻詳細の件数 */
DECLARE @numDenpyoNumber    numeric(8, 0)   /* 伝票番号 */
DECLARE @numOutputKubun     numeric(1, 0)   /* 割戻伝票出力区分 */
DECLARE @numTenpoCd         numeric(4, 0)   /* 伝票出力店舗CD */
DECLARE @numBumonCd         numeric(4, 0)   /* 伝票出力部門CD */
DECLARE @numSpecialKubun    numeric(1, 0)   /* 特殊条件区分 */

/* WS_割戻詳細のセンターフィー伝票番号更新処理用 */
DECLARE @numWSKigyoCd               numeric(8, 0)   /* 企業CD */
DECLARE @numWSTenpoCd               numeric(4, 0)   /* 店舗CD */
DECLARE @numWSBumonCd               numeric(4, 0)   /* 部門CD */
DECLARE @numWSShiiresakiCd          numeric(8, 0)   /* 仕入先CD */
DECLARE @numWSShiiresakiEigyoCd     numeric(8, 0)   /* 仕入先営業所CD */
DECLARE @numWSKamokuCd              numeric(8, 0)   /* 科目CD */
DECLARE @numWSCenterFee             numeric(8, 0)   /* センターフィー伝票番号 */
DECLARE @varWSKigyoShokuzaiCd       nvarchar(13)    /* 企業食材CD */
DECLARE @varWSGyoshaShokuzaiCd      nvarchar(13)    /* 業者食材CD */
DECLARE @numWSWarimodoshi           money           /* 食材割戻額 */
DECLARE @numWSTenpoTanka      money           /* 店舗割戻額 */
DECLARE @numWSTaxRate               money           /* 消費税率 */

/* センターフィー伝票作成時のその他変数 */
DECLARE @numRowNumber           numeric(8, 0)   /* 行番号 */

/***************************************************
    ログテーブルのチェック
 ***************************************************/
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

/***************************************************
    締・仮締のチェック
 ***************************************************/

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

/***************************************************
    データの追加・更新・削除チェック
 ***************************************************/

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

Begin_Procedure:

/***************************************************
    WS_割戻詳細の登録・更新
 ***************************************************/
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
   ,0
   ,0
   ,0
   ,0
   ,0
   ,0
   ,9
   ,0
   ,0
   ,M_割戻基本設定.割戻単価桁数
   ,M_割戻基本設定.割戻単価端数処理
   ,M_割戻基本設定.割戻金額計算単位
   ,M_割戻基本設定.割戻金額端数処理
   ,IsNull(S_仕入伝票ｻﾌﾞHF.消費税率, 8)
   ,M_業者企業食材.消費税区分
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
    M_業者企業食材 WITH(NOLOCK)
ON
    M_業者企業食材.企業CD = S_仕入伝票HF.企業CD
AND M_業者企業食材.業者CD = S_仕入伝票HF.仕入先CD
AND M_業者企業食材.企業食材CD = S_仕入伝票MF.企業食材CD
AND M_業者企業食材.業者食材CD = S_仕入伝票MF.業者食材CD
INNER JOIN
    M_企業 WITH(NOLOCK)
ON
    M_企業.企業CD = S_仕入伝票HF.企業CD
INNER JOIN 
    M_割戻基本設定 WITH(NOLOCK)
ON
    M_割戻基本設定.企業CD = @KigyoCd
AND M_割戻基本設定.仕入先CD = @ShiiresakiCd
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

/***************************************************
    ｾﾝﾀｰﾌｨｰ伝票を作成する場合、ｾﾝﾀｰﾌｨｰ伝票番号の付番
 ***************************************************/
    IF @CalculateKubun = 1
    BEGIN
        /* ｾﾝﾀｰﾌｨｰ伝票を本部単位に伝票作成するか店舗部門単位に伝票作成するかを判断 */
        SELECT
            @numOutputKubun  = 割戻伝票出力区分
           ,@numTenpoCd      = 割戻伝票出力店舗CD
           ,@numBumonCd      = 割戻伝票出力部門CD
           ,@numSpecialKubun = 特殊条件区分
        FROM
            M_割戻基本設定 WITH(NOLOCK)
        WHERE
            企業CD   = @KigyoCd
        AND 仕入先CD = @ShiiresakiCd

        SET @intError = @@ERROR
        IF @intError <> 0
            GOTO Error_RollBack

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
                AND S_仕入伝票HF.店舗CD = CASE WHEN @numOutputKubun = 1 THEN WS_割戻詳細.店舗CD ELSE @numTenpoCd END
                AND S_仕入伝票HF.部門CD = CASE WHEN @numOutputKubun = 1 THEN WS_割戻詳細.部門CD ELSE @numBumonCd END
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

            SET @intError = @@ERROR
            IF @intError <> 0
                GOTO Error_RollBack
            BEGIN
                IF @numOutputKubun = 1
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

                        SET @intError = @@ERROR
                        IF @intError <> 0
                            GOTO Error_RollBack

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

                    SET @intError = @@ERROR
                    IF @intError <> 0
                        GOTO Error_RollBack
                END
            END
            /* 仕入最終伝票番号の更新 */
            UPDATE
                M_企業
            SET
                仕入最終伝票番号 = @numWSCenterFee
            WHERE
                企業CD = @KigyoCd

            SET @intError = @@ERROR
            IF @intError <> 0
                GOTO Error_RollBack
        END
    END

/***************************************************
    WS_割戻詳細の更新（金額系の計算）
 ***************************************************/

    /* 税抜仕入単価の計算 */
    UPDATE
        WS_割戻詳細
    SET
        税抜仕入単価 =
            CEILING   /* 切り上げ */
                    (
                    (
                    ABS
                    (
                    CASE WHEN 消費税区分 = 1
                    THEN 仕入単価 / (1.0 + 消費税率 * 0.01)
                    ELSE 仕入単価
                    END
                    )
                    ) * POWER(10, 2)
                    ) / POWER(10, 2)
                    * CASE WHEN CASE WHEN 消費税区分 = 1 THEN 仕入単価 / (1.0 + 消費税率 * 0.01) ELSE 仕入単価 END < 0 THEN (-1) ELSE 1 END
    WHERE
        WS_割戻詳細.企業CD = @KigyoCd
    AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
    AND WS_割戻詳細.作成日時 = @varCreateDateTime
    AND WS_割戻詳細.AspitID = @varAspitId

    /* 仕入金額の計算 */
    UPDATE
        WS_割戻詳細
    SET
        WS_割戻詳細.仕入金額 =
            CASE WHEN M_企業仕入先.合計端数処理区分 = 0
            THEN FLOOR          /* 切り捨て */
                (
                ABS(税抜仕入単価 * 仕入数量) * CASE WHEN 仕入数量 < 0 THEN (-1) ELSE 1 END
                )
            ELSE CASE WHEN M_企業仕入先.合計端数処理区分 = 1
                 THEN ROUND     /* 四捨五入 */
                    (
                    税抜仕入単価 * 仕入数量
                    ,0
                    )
                 ELSE CEILING   /* 切り上げ */
                    (
                    ABS(税抜仕入単価 * 仕入数量) * CASE WHEN 仕入数量 < 0 THEN (-1) ELSE 1 END
                    )
                 END
            END
    FROM
        WS_割戻詳細
    LEFT JOIN
        M_企業仕入先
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
        割戻後食材単価 = 
            CASE WHEN 割戻単価端数処理 = 0
            THEN FLOOR          /* 切り捨て */
                (
                (
                ABS
                (
                税抜仕入単価 -
                CASE WHEN 価格設定 = 1
                THEN (税抜仕入単価 * 価格 * 0.01)
                ELSE 価格
                END
                )
                ) * POWER(10, 割戻単価桁数)
                ) / POWER(10, 割戻単価桁数)
                * CASE WHEN 税抜仕入単価 < CASE WHEN 価格設定 = 1 THEN (税抜仕入単価 * 価格 * 0.01) ELSE 価格 END THEN (-1) ELSE 1 END
            ELSE CASE WHEN 割戻単価端数処理 = 1
                 THEN ROUND     /* 四捨五入 */
                    (
                    税抜仕入単価 -
                    CASE WHEN 価格設定 = 1
                    THEN (税抜仕入単価 * 価格 * 0.01)
                    ELSE 価格
                    END
                    ,割戻単価桁数
                    )
                 ELSE CEILING   /* 切り上げ */
                    (
                    (
                    ABS
                    (
                    税抜仕入単価 -
                    CASE WHEN 価格設定 = 1
                    THEN (税抜仕入単価 * 価格 * 0.01)
                    ELSE 価格
                    END
                    )
                    ) * POWER(10, 割戻単価桁数)
                    ) / POWER(10, 割戻単価桁数)
                    * CASE WHEN 税抜仕入単価 < CASE WHEN 価格設定 = 1 THEN (税抜仕入単価 * 価格 * 0.01) ELSE 価格 END THEN (-1) ELSE 1 END
                 END
            END
    WHERE
        WS_割戻詳細.企業CD = @KigyoCd
    AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
    AND WS_割戻詳細.作成日時 = @varCreateDateTime
    AND WS_割戻詳細.AspitID = @varAspitId

    /* 割戻単価 */
    UPDATE
        WS_割戻詳細
    SET
        割戻単価 =
            税抜仕入単価 - 割戻後食材単価
    WHERE
        WS_割戻詳細.企業CD = @KigyoCd
    AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
    AND WS_割戻詳細.作成日時 = @varCreateDateTime
    AND WS_割戻詳細.AspitID = @varAspitId

    /* 割戻後食材金額 */
    UPDATE
        WS_割戻詳細
    SET
        割戻後食材金額 =
        ISNULL
            (
            CASE WHEN WS_割戻詳細.割戻金額端数処理 = 0
            THEN FLOOR          /* 切り捨て */
            (
            ABS(割戻後食材単価 * 仕入数量)
            ) * CASE WHEN 仕入数量 < 0 THEN (-1) ELSE 1 END
            ELSE CASE WHEN WS_割戻詳細.割戻金額端数処理 = 1
                 THEN ROUND     /* 四捨五入 */
                 (
                 割戻後食材単価 * 仕入数量
                 ,0
                 )
                 ELSE CEILING   /* 切り上げ */
                 (
                 ABS(割戻後食材単価 * 仕入数量)
                 ) * CASE WHEN 仕入数量 < 0 THEN (-1) ELSE 1 END
                 END
            END
            , 0)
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
    トランザクション開始
 ***************************************************/

 BEGIN TRANSACTION

 /***************************************************
    センターフィー伝票のクリア
 ***************************************************/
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
             発注数量     = 0
            ,出荷数量     = 0
            ,仕入数量     = 0
            ,店舗仕入単価 = 0
            ,店舗仕入金額 = 0
            ,仕入単価     = 0
            ,仕入金額     = 0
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
             店舗伝票合計金額       = 0
            ,店舗伝票外税対象金額   = 0
            ,店舗伝票外税消費税金額 = 0
            ,伝票合計金額           = 0
            ,伝票外税対象金額       = 0
            ,伝票外税消費税金額     = 0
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
             伝票内税消費税金額       = 0
            ,店舗伝票内税消費税金額   = 0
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
             発注数量     = 0
            ,出荷数量     = 0
            ,売上数量     = 0
            ,店舗売上単価 = 0
            ,店舗売上金額 = 0
            ,売上単価     = 0
            ,売上金額     = 0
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
             店舗伝票合計金額       = 0
            ,店舗伝票外税対象金額   = 0
            ,店舗伝票外税消費税金額 = 0
            ,伝票合計金額           = 0
            ,伝票外税対象金額       = 0
            ,伝票外税消費税金額     = 0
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
             伝票内税消費税金額       = 0
            ,店舗伝票内税消費税金額   = 0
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

/* ■割戻情報を削除する■ */
DELETE FROM
    S_割戻詳細
WHERE
    企業CD = @KigyoCd
AND 仕入先CD = @ShiiresakiCd
AND 精算仕入日 BETWEEN @ShoriDateFrom AND @ShoriDateTo

SET @intError = @@ERROR
IF @intError <> 0
    GOTO Error_RollBack

/***************************************************
    S_割戻詳細登録
 ***************************************************/

INSERT INTO
    S_割戻詳細
        (
        企業CD
       ,企業名称
       ,仕入先CD
       ,仕入先名称
       ,月度
       ,企業伝票番号
       ,センターフィー伝票番号
       ,店舗CD
       ,店舗名称
       ,部門CD
       ,部門名称
       ,行番号
       ,企業食材CD
       ,企業食材名称
       ,業者食材CD
       ,業者食材名称
       ,大分類CD
       ,大分類名称
       ,仕入日
       ,精算仕入日
       ,仕入数量
       ,仕入単価
       ,仕入金額
       ,割戻後食材単価
       ,割戻後食材金額
       ,割戻単価
       ,食材割戻額
       ,ﾕｰｻﾞID
       ,更新日付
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
    WS_割戻詳細.企業CD = @KigyoCd
AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
AND WS_割戻詳細.作成日時 = @varCreateDateTime
AND WS_割戻詳細.AspitID = @varAspitId
AND WS_割戻詳細.精算仕入日 BETWEEN @ShoriDateFrom AND @ShoriDateTo

SET @intError = @@ERROR
IF @intError <> 0
    GOTO Error_RollBack

/* センターフィー伝票作成有無の判断 */
IF @CalculateKubun = 0
    GOTO Make_History

/***************************************************
    センターフィー伝票の作成
 ***************************************************/

/* 消費税率の取得 */
SELECT
    @numWSTaxRate = CASE WHEN @ShoriDateTo >= M_コントロール.新消費税開始日 THEN M_コントロール.新消費税率 ELSE M_コントロール.旧消費税率 END
FROM
    M_コントロール

/* センターフィー伝票作成のための情報取得 */
BEGIN
    IF @numSpecialKubun = 1     /* 物流区分を利用する場合 */
    BEGIN
        DECLARE CenterFeeDataList CURSOR FOR
        SELECT
            WS_割戻詳細.企業CD
           ,WS_割戻詳細.仕入先CD
           ,CASE WHEN @numOutputKubun = 1 THEN WS_割戻詳細.店舗CD ELSE @numTenpoCd END
           ,CASE WHEN @numOutputKubun = 1 THEN WS_割戻詳細.部門CD ELSE @numBumonCd END
           ,ISNULL(M_仕入先営業所設定.営業所CD, 0)
           ,M_大分類.科目CD
           ,WS_割戻詳細.ｾﾝﾀｰﾌｨｰ伝票番号
           ,M_ｾﾝﾀｰﾌｨｰ.企業食材CD
           ,VM_店舗使用食材一覧.業者食材CD
           ,SUM(WS_割戻詳細.食材割戻額)
           ,CEILING
            (
            (
            ABS
            (
            CASE WHEN M_業者企業食材_ｾﾝﾀｰﾌｨｰ.新単価開始日 >= @ShoriDateTo
                 THEN CASE WHEN M_業者企業食材_ｾﾝﾀｰﾌｨｰ.消費税区分 = 1
                           THEN VM_店舗使用食材一覧.店舗旧売価 / (1.0 + @numWSTaxRate * 0.01)
                           ELSE VM_店舗使用食材一覧.店舗旧売価
                      END
                 ELSE CASE WHEN M_業者企業食材_ｾﾝﾀｰﾌｨｰ.消費税区分 = 1
                           THEN VM_店舗使用食材一覧.店舗新売価 / (1.0 + @numWSTaxRate * 0.01)
                           ELSE VM_店舗使用食材一覧.店舗新売価
                      END
            END
            )
            ) * POWER(10, 2)
            ) / POWER(10, 2)
            * CASE WHEN CASE WHEN M_業者企業食材_ｾﾝﾀｰﾌｨｰ.新単価開始日 >= @ShoriDateTo
                             THEN CASE WHEN M_業者企業食材_ｾﾝﾀｰﾌｨｰ.消費税区分 = 1
                                       THEN VM_店舗使用食材一覧.店舗旧売価 / (1.0 + @numWSTaxRate * 0.01)
                                       ELSE VM_店舗使用食材一覧.店舗旧売価
                                  END
                             ELSE CASE WHEN M_業者企業食材_ｾﾝﾀｰﾌｨｰ.消費税区分 = 1
                                       THEN VM_店舗使用食材一覧.店舗新売価 / (1.0 + @numWSTaxRate * 0.01)
                                       ELSE VM_店舗使用食材一覧.店舗新売価
                                  END
                        END < 0 THEN (-1) ELSE 1 END
        FROM
            WS_割戻詳細 WITH(NOLOCK)
        LEFT JOIN
            M_ｾﾝﾀｰﾌｨｰ WITH(NOLOCK)
        ON
            M_ｾﾝﾀｰﾌｨｰ.企業CD   = WS_割戻詳細.企業CD
        AND M_ｾﾝﾀｰﾌｨｰ.仕入先CD = WS_割戻詳細.仕入先CD
        LEFT JOIN
            M_科目 WITH(NOLOCK)
        ON
            M_科目.企業CD = WS_割戻詳細.企業CD
        AND M_科目.科目CD = WS_割戻詳細.科目CD
        LEFT JOIN
            M_仕入先営業所設定 WITH(NOLOCK)
        ON
            M_仕入先営業所設定.企業CD = WS_割戻詳細.企業CD
        AND M_仕入先営業所設定.仕入先CD = WS_割戻詳細.仕入先CD
        AND M_仕入先営業所設定.店舗CD = CASE WHEN @numOutputKubun = 1 THEN WS_割戻詳細.店舗CD ELSE @numTenpoCd END
        LEFT JOIN
            VM_店舗使用食材一覧 WITH(NOLOCK)
        ON
            VM_店舗使用食材一覧.企業CD = WS_割戻詳細.企業CD
        AND VM_店舗使用食材一覧.仕入先CD = WS_割戻詳細.仕入先CD
        AND VM_店舗使用食材一覧.店舗CD = CASE WHEN @numOutputKubun = 1 THEN WS_割戻詳細.店舗CD ELSE @numTenpoCd END
        AND VM_店舗使用食材一覧.企業食材CD = M_ｾﾝﾀｰﾌｨｰ.企業食材CD
        AND VM_店舗使用食材一覧.開始日 <= @ShoriDateTo
        AND VM_店舗使用食材一覧.終了日 >= @ShoriDateTo
        INNER JOIN
            M_業者企業食材 AS M_業者企業食材_明細 WITH(NOLOCK)
        ON
            M_業者企業食材_明細.企業CD = WS_割戻詳細.企業CD
        AND M_業者企業食材_明細.業者CD = WS_割戻詳細.仕入先CD
        AND M_業者企業食材_明細.企業食材CD = WS_割戻詳細.企業食材CD
        AND M_業者企業食材_明細.業者食材CD = WS_割戻詳細.業者食材CD
        INNER JOIN
            M_業者企業食材 AS M_業者企業食材_ｾﾝﾀｰﾌｨｰ WITH(NOLOCK)
        ON
            M_業者企業食材_ｾﾝﾀｰﾌｨｰ.企業CD = WS_割戻詳細.企業CD
        AND M_業者企業食材_ｾﾝﾀｰﾌｨｰ.業者CD = WS_割戻詳細.仕入先CD
        AND M_業者企業食材_ｾﾝﾀｰﾌｨｰ.企業食材CD = M_ｾﾝﾀｰﾌｨｰ.企業食材CD
        AND M_業者企業食材_ｾﾝﾀｰﾌｨｰ.業者食材CD = VM_店舗使用食材一覧.業者食材CD
        INNER JOIN
            M_企業食材 WITH(NOLOCK)
        ON
            M_企業食材.企業CD = WS_割戻詳細.企業CD
        AND M_企業食材.企業食材CD = M_ｾﾝﾀｰﾌｨｰ.企業食材CD
        LEFT JOIN
            M_大分類
        ON
            M_大分類.企業CD = WS_割戻詳細.企業CD
        AND M_大分類.大分類CD = M_企業食材.大分類CD
        INNER JOIN
            M_納品先部門関連付け WITH(NOLOCK)
        ON
            @numSpecialKubun = 1
        AND M_納品先部門関連付け.企業CD = WS_割戻詳細.企業CD
        AND M_納品先部門関連付け.店舗CD = WS_割戻詳細.店舗CD
        AND M_納品先部門関連付け.部門CD = WS_割戻詳細.部門CD
        INNER JOIN
            M_納品先 WITH(NOLOCK)
        ON
            @numSpecialKubun = 1
        AND M_納品先.企業CD = WS_割戻詳細.企業CD
        AND M_納品先.納品先CD = M_納品先部門関連付け.納品先CD
        WHERE
            WS_割戻詳細.作成日時 = @varCreateDateTime
        AND WS_割戻詳細.AspitID = @varAspitId
        AND WS_割戻詳細.企業CD = @KigyoCd
        AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
        AND M_業者企業食材_明細.物流区分 = 1
        AND M_納品先.ｾﾝﾀｰﾌｨｰ対象ﾌﾗｸﾞ = 1
        GROUP BY
            WS_割戻詳細.企業CD
           ,WS_割戻詳細.仕入先CD
           ,CASE WHEN @numOutputKubun = 1 THEN WS_割戻詳細.店舗CD ELSE @numTenpoCd END
           ,CASE WHEN @numOutputKubun = 1 THEN WS_割戻詳細.部門CD ELSE @numBumonCd END
           ,ISNULL(M_仕入先営業所設定.営業所CD, 0)
           ,M_大分類.科目CD
           ,WS_割戻詳細.ｾﾝﾀｰﾌｨｰ伝票番号
           ,M_ｾﾝﾀｰﾌｨｰ.企業食材CD
           ,VM_店舗使用食材一覧.業者食材CD
           ,M_業者企業食材_ｾﾝﾀｰﾌｨｰ.新単価開始日
           ,M_業者企業食材_ｾﾝﾀｰﾌｨｰ.消費税区分
           ,VM_店舗使用食材一覧.店舗旧売価
           ,VM_店舗使用食材一覧.店舗新売価
    END
    ELSE        /* 物流区分を利用しない場合 */
    BEGIN
        DECLARE CenterFeeDataList CURSOR FOR
        SELECT
            WS_割戻詳細.企業CD
           ,WS_割戻詳細.仕入先CD
           ,CASE WHEN @numOutputKubun = 1 THEN WS_割戻詳細.店舗CD ELSE @numTenpoCd END
           ,CASE WHEN @numOutputKubun = 1 THEN WS_割戻詳細.部門CD ELSE @numBumonCd END
           ,ISNULL(M_仕入先営業所設定.営業所CD, 0)
           ,M_大分類.科目CD
           ,WS_割戻詳細.ｾﾝﾀｰﾌｨｰ伝票番号
           ,M_ｾﾝﾀｰﾌｨｰ.企業食材CD
           ,VM_店舗使用食材一覧.業者食材CD
           ,SUM(WS_割戻詳細.食材割戻額)
           ,CEILING
            (
            (
            ABS
            (
            CASE WHEN M_業者企業食材.新単価開始日 >= @ShoriDateTo
                 THEN CASE WHEN M_業者企業食材.消費税区分 = 1
                           THEN VM_店舗使用食材一覧.店舗旧売価 / (1.0 + @numWSTaxRate * 0.01)
                           ELSE VM_店舗使用食材一覧.店舗旧売価
                      END
                 ELSE CASE WHEN M_業者企業食材.消費税区分 = 1
                           THEN VM_店舗使用食材一覧.店舗新売価 / (1.0 + @numWSTaxRate * 0.01)
                           ELSE VM_店舗使用食材一覧.店舗新売価
                      END
            END
            )
            ) * POWER(10, 2)
            ) / POWER(10, 2)
            * CASE WHEN CASE WHEN M_業者企業食材.新単価開始日 >= @ShoriDateTo
                             THEN CASE WHEN M_業者企業食材.消費税区分 = 1
                                       THEN VM_店舗使用食材一覧.店舗旧売価 / (1.0 + @numWSTaxRate * 0.01)
                                       ELSE VM_店舗使用食材一覧.店舗旧売価
                                  END
                             ELSE CASE WHEN M_業者企業食材.消費税区分 = 1
                                       THEN VM_店舗使用食材一覧.店舗新売価 / (1.0 + @numWSTaxRate * 0.01)
                                       ELSE VM_店舗使用食材一覧.店舗新売価
                                  END
                        END < 0 THEN (-1) ELSE 1 END
        FROM
            WS_割戻詳細 WITH(NOLOCK)
        LEFT JOIN
            M_ｾﾝﾀｰﾌｨｰ WITH(NOLOCK)
        ON
            M_ｾﾝﾀｰﾌｨｰ.企業CD   = WS_割戻詳細.企業CD
        AND M_ｾﾝﾀｰﾌｨｰ.仕入先CD = WS_割戻詳細.仕入先CD
        LEFT JOIN
            M_科目 WITH(NOLOCK)
        ON
            M_科目.企業CD = WS_割戻詳細.企業CD
        AND M_科目.科目CD = WS_割戻詳細.科目CD
        LEFT JOIN
            M_仕入先営業所設定 WITH(NOLOCK)
        ON
            M_仕入先営業所設定.企業CD = WS_割戻詳細.企業CD
        AND M_仕入先営業所設定.仕入先CD = WS_割戻詳細.仕入先CD
        AND M_仕入先営業所設定.店舗CD = CASE WHEN @numOutputKubun = 1 THEN WS_割戻詳細.店舗CD ELSE @numTenpoCd END
        LEFT JOIN
            VM_店舗使用食材一覧 WITH(NOLOCK)
        ON
            VM_店舗使用食材一覧.企業CD = WS_割戻詳細.企業CD
        AND VM_店舗使用食材一覧.仕入先CD = WS_割戻詳細.仕入先CD
        AND VM_店舗使用食材一覧.店舗CD = CASE WHEN @numOutputKubun = 1 THEN WS_割戻詳細.店舗CD ELSE @numTenpoCd END
        AND VM_店舗使用食材一覧.企業食材CD = M_ｾﾝﾀｰﾌｨｰ.企業食材CD
        AND VM_店舗使用食材一覧.開始日 <= @ShoriDateTo
        AND VM_店舗使用食材一覧.終了日 >= @ShoriDateTo
        INNER JOIN
            M_業者企業食材 WITH(NOLOCK)
        ON
            M_業者企業食材.企業CD = WS_割戻詳細.企業CD
        AND M_業者企業食材.業者CD = WS_割戻詳細.仕入先CD
        AND M_業者企業食材.企業食材CD = M_ｾﾝﾀｰﾌｨｰ.企業食材CD
        AND M_業者企業食材.業者食材CD = VM_店舗使用食材一覧.業者食材CD
        INNER JOIN
            M_企業食材 WITH(NOLOCK)
        ON
            M_企業食材.企業CD = WS_割戻詳細.企業CD
        AND M_企業食材.企業食材CD = M_ｾﾝﾀｰﾌｨｰ.企業食材CD
        LEFT JOIN
            M_大分類
        ON
            M_大分類.企業CD = WS_割戻詳細.企業CD
        AND M_大分類.大分類CD = M_企業食材.大分類CD
        WHERE
            WS_割戻詳細.企業CD = @KigyoCd
        AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
        AND WS_割戻詳細.作成日時 = @varCreateDateTime
        AND WS_割戻詳細.AspitID = @varAspitId
        GROUP BY
            WS_割戻詳細.企業CD
           ,WS_割戻詳細.仕入先CD
           ,CASE WHEN @numOutputKubun = 1 THEN WS_割戻詳細.店舗CD ELSE @numTenpoCd END
           ,CASE WHEN @numOutputKubun = 1 THEN WS_割戻詳細.部門CD ELSE @numBumonCd END
           ,ISNULL(M_仕入先営業所設定.営業所CD, 0)
           ,M_大分類.科目CD
           ,WS_割戻詳細.ｾﾝﾀｰﾌｨｰ伝票番号
           ,M_ｾﾝﾀｰﾌｨｰ.企業食材CD
           ,VM_店舗使用食材一覧.業者食材CD
           ,M_業者企業食材.新単価開始日
           ,M_業者企業食材.消費税区分
           ,VM_店舗使用食材一覧.店舗旧売価
           ,VM_店舗使用食材一覧.店舗新売価
    END
END

SET @intError = @@ERROR
IF @intError <> 0
    GOTO Error_RollBack

OPEN CenterFeeDataList
FETCH NEXT FROM CenterFeeDataList
INTO @numWSKigyoCd
    ,@numWSShiiresakiCd
    ,@numWSTenpoCd
    ,@numWSBumonCd
    ,@numWSShiiresakiEigyoCd
    ,@numWSKamokuCd
    ,@numWSCenterFee
    ,@varWSKigyoShokuzaiCd
    ,@varWSGyoshaShokuzaiCd
    ,@numWSWarimodoshi
    ,@numWSTenpoTanka

DECLARE @numWSTaxKingaku numeric
DECLARE @numWSTenpoTaxKingaku numeric

WHILE @@FETCH_STATUS = 0
BEGIN

    /* 外税消費税金額の計算 */

    SELECT
        @numWSTaxKingaku =      CASE WHEN [消費税端数処理区分] = 0
                                     THEN FLOOR(ABS(@numWSWarimodoshi * @numWSTaxRate * 0.01
                                     ) / POWER(10,CASE WHEN [消費税端数桁数] - 1 < 0 THEN 0 ELSE [消費税端数桁数] - 1 END)
                                     ) * POWER(10,CASE WHEN [消費税端数桁数] - 1 < 0 THEN 0 ELSE [消費税端数桁数] - 1 END)
                                     ELSE CASE WHEN [消費税端数処理区分] = 1
                                               THEN ROUND(ABS(@numWSWarimodoshi * @numWSTaxRate * 0.01
                                               ) / POWER(10,CASE WHEN [消費税端数桁数] - 1 < 0 THEN 0 ELSE [消費税端数桁数] - 1 END)
                                               , 0) * POWER(10,CASE WHEN [消費税端数桁数] - 1 < 0 THEN 0 ELSE [消費税端数桁数] - 1 END)
                                               ELSE CEILING(ABS(@numWSWarimodoshi * @numWSTaxRate * 0.01
                                               ) / POWER(10,CASE WHEN [消費税端数桁数] - 1 < 0 THEN 0 ELSE [消費税端数桁数] - 1 END)
                                               ) * POWER(10,CASE WHEN [消費税端数桁数] - 1 < 0 THEN 0 ELSE [消費税端数桁数] - 1 END)
                                          END
                                END * CASE WHEN (@numWSWarimodoshi * @numWSTaxRate * 0.01) < 0 THEN (-1) ELSE 1 END
       ,@numWSTenpoTaxKingaku = CASE WHEN [消費税端数処理区分] = 0
                                     THEN FLOOR(ABS(@numWSTenpoTanka * @numWSTaxRate * 0.01
                                     ) / POWER(10,CASE WHEN [消費税端数桁数] - 1 < 0 THEN 0 ELSE [消費税端数桁数] - 1 END)
                                     ) * POWER(10,CASE WHEN [消費税端数桁数] - 1 < 0 THEN 0 ELSE [消費税端数桁数] - 1 END)
                                     ELSE CASE WHEN [消費税端数処理区分] = 1
                                               THEN ROUND(ABS(@numWSTenpoTanka * @numWSTaxRate * 0.01
                                               ) / POWER(10,CASE WHEN [消費税端数桁数] - 1 < 0 THEN 0 ELSE [消費税端数桁数] - 1 END)
                                               , 0) * POWER(10,CASE WHEN [消費税端数桁数] - 1 < 0 THEN 0 ELSE [消費税端数桁数] - 1 END)
                                               ELSE CEILING(ABS(@numWSTenpoTanka * @numWSTaxRate * 0.01
                                               ) / POWER(10,CASE WHEN [消費税端数桁数] - 1 < 0 THEN 0 ELSE [消費税端数桁数] - 1 END)
                                               ) / POWER(10,CASE WHEN [消費税端数桁数] - 1 < 0 THEN 0 ELSE [消費税端数桁数] - 1 END)
                                          END
                                END * CASE WHEN (@numWSTenpoTanka * @numWSTaxRate * 0.01) < 0 THEN (-1) ELSE 1 END
    FROM
        [M_企業仕入先]
    WHERE
        [企業CD] = @numWSKigyoCd
    AND [仕入先CD] = @numWSShiiresakiCd

    /* ▼▼▼仕入伝票MFの存在チェック▼▼▼ */
    SET @intChkNum = NULL
    SELECT
        @intChkNum = 企業CD
    FROM
        S_仕入伝票MF WITH(NOLOCK)
    WHERE
        企業CD       = @numWSKigyoCd
    AND 企業伝票番号 = @numWSCenterFee
    AND 行番号       = 1

    SET @intError = @@ERROR
    IF @intError <> 0
        GOTO Error_RollBack

    /* S_仕入伝票MFの作成 */
    IF @intChkNum IS NULL
    BEGIN
        /* ■INSERT■ */
        INSERT INTO
            S_仕入伝票MF
            (
                 企業CD
                ,企業伝票番号
                ,行番号
                ,企業食材CD
                ,業者食材CD
                ,発注数量
                ,出荷数量
                ,仕入数量
                ,店舗仕入単価
                ,店舗仕入金額
                ,仕入単価
                ,仕入金額
                ,摘要CD
                ,摘要文言
                ,ﾕｰｻﾞID
                ,更新日付
            )
        SELECT
             @numWSKigyoCd
            ,@numWSCenterFee
            ,1
            ,@varWSKigyoShokuzaiCd
            ,@varWSGyoshaShokuzaiCd
            ,0
            ,1
            ,1
            ,@numWSTenpoTanka
            ,@numWSTenpoTanka
            ,@numWSWarimodoshi
            ,@numWSWarimodoshi
            ,0
            ,''
            ,@ExecuteUserId
            ,@varSystemDateTime
    END
    ELSE
    BEGIN
        /* ■UPDATE■ */
        UPDATE
            S_仕入伝票MF
        SET
             企業食材CD   = @varWSKigyoShokuzaiCd
            ,業者食材CD   = @varWSGyoshaShokuzaiCd
            ,発注数量     = 0
            ,出荷数量     = 1
            ,仕入数量     = 1
            ,店舗仕入単価 = @numWSTenpoTanka
            ,店舗仕入金額 = @numWSTenpoTanka
            ,仕入単価     = @numWSWarimodoshi
            ,仕入金額     = @numWSWarimodoshi
            ,摘要CD       = 0
            ,摘要文言     = ''
            ,ﾕｰｻﾞID       = @ExecuteUserId
            ,更新日付     = @varSystemDateTime
        WHERE
            企業CD       = @numWSKigyoCd
        AND 企業伝票番号 = @numWSCenterFee
        AND 行番号       = 1
    END

    SET @intError = @@ERROR
    IF @intError <> 0
        GOTO Error_RollBack

    /* ▼▼▼仕入伝票HFの存在チェック▼▼▼ */
    SET @intChkNum = NULL
    SELECT
        @intChkNum = 企業CD
    FROM
        S_仕入伝票HF WITH(NOLOCK)
    WHERE
        企業CD       = @numWSKigyoCd
    AND 企業伝票番号 = @numWSCenterFee

    /* S_仕入伝票HFの作成 */
    IF @intChkNum IS NULL
    BEGIN
        /* ■INSERT■ */
        INSERT INTO
            S_仕入伝票HF
            (
                 企業CD
                ,企業伝票番号
                ,元企業伝票番号
                ,仕入先伝票番号
                ,店舗CD
                ,部門CD
                ,仕入先CD
                ,仕入先営業所CD
                ,科目CD
                ,発注日
                ,仕入日
                ,精算仕入日
                ,検品区分
                ,伝票区分
                ,支払区分
                ,店舗伝票合計金額
                ,店舗伝票外税対象金額
                ,店舗伝票外税消費税金額
                ,伝票合計金額
                ,伝票外税対象金額
                ,伝票外税消費税金額
                ,検品日時
                ,更新ﾌﾗｸﾞ
                ,伝票発行区分
                ,備考
                ,摘要設定
                ,ﾕｰｻﾞID
                ,更新日付
            )
        SELECT
             @numWSKigyoCd
            ,@numWSCenterFee
            ,0
            ,0
            ,@numWSTenpoCd
            ,@numWSBumonCd
            ,@numWSShiiresakiCd
            ,@numWSShiiresakiEigyoCd
            ,@numWSKamokuCd
            ,''
            ,@ShoriDateTo
            ,@ShoriDateTo
            ,0
            ,1
            ,0
            ,@numWSTenpoTanka
            ,@numWSTenpoTanka
            ,@numWSTenpoTaxKingaku
            ,@numWSWarimodoshi
            ,@numWSWarimodoshi
            ,@numWSTaxKingaku
            ,@varSystemDateTime
            ,9
            ,0
            ,''
            ,0
            ,@ExecuteUserId
            ,@varSystemDateTime
    END
    ELSE
    BEGIN
        /* ■UPDATE■ */
        UPDATE
            S_仕入伝票HF
        SET
             元企業伝票番号          = 0
            ,仕入先伝票番号          = 0
            ,店舗CD                  = @numWSTenpoCd
            ,部門CD                  = @numWSBumonCd
            ,仕入先CD                = @numWSShiiresakiCd
            ,仕入先営業所CD          = @numWSShiiresakiEigyoCd
            ,科目CD                  = @numWSKamokuCd
            ,発注日                  = ''
            ,仕入日                  = @ShoriDateTo
            ,精算仕入日              = @ShoriDateTo
            ,検品区分                = 0
            ,伝票区分                = 1
            ,支払区分                = 0
            ,店舗伝票合計金額        = @numWSTenpoTanka
            ,店舗伝票外税対象金額    = @numWSTenpoTanka
            ,店舗伝票外税消費税金額  = @numWSTenpoTaxKingaku
            ,伝票合計金額            = @numWSWarimodoshi
            ,伝票外税対象金額        = @numWSWarimodoshi
            ,伝票外税消費税金額      = @numWSTaxKingaku
            ,更新ﾌﾗｸﾞ                = 9
            ,伝票発行区分            = 0
            ,備考                    = ''
            ,摘要設定                = 0
            ,ﾕｰｻﾞID                  = @ExecuteUserId
            ,更新日付                = @varSystemDateTime
        WHERE
            企業CD       = @numWSKigyoCd
        AND 企業伝票番号 = @numWSCenterFee
    END

    SET @intError = @@ERROR
    IF @intError <> 0
        GOTO Error_RollBack

    /* S_仕入伝票ｻﾌﾞHFの作成 */
    IF @intChkNum IS NULL
    BEGIN
        /* ■INSERT■ */
        INSERT INTO
            S_仕入伝票ｻﾌﾞHF
            (
                 企業CD
                ,企業伝票番号
                ,配送ﾊﾟﾀｰﾝCD
                ,消費税率
                ,伝票内税消費税金額
                ,店舗伝票内税消費税金額
                ,ﾕｰｻﾞID
                ,更新日付
            )
        SELECT
             @numWSKigyoCd
            ,@numWSCenterFee
            ,0
            ,@numWSTaxRate
            ,0
            ,0
            ,@ExecuteUserId
            ,@varSystemDateTime
    END
    ELSE
    BEGIN
        /* ■UPDATE■ */
        UPDATE
            S_仕入伝票ｻﾌﾞHF
        SET
             配送ﾊﾟﾀｰﾝCD            = 0
            ,消費税率               = @numWSTaxRate
            ,伝票内税消費税金額     = 0
            ,店舗伝票内税消費税金額 = 0
            ,ﾕｰｻﾞID                 = @ExecuteUserId
            ,更新日付               = @varSystemDateTime
        WHERE
            企業CD       = @numWSKigyoCd
        AND 企業伝票番号 = @numWSCenterFee
    END

    SET @intError = @@ERROR
    IF @intError <> 0
        GOTO Error_RollBack

    /* ▼▼▼売上伝票MFの存在チェック▼▼▼ */
    SET @intChkNum = NULL
    SELECT
        @intChkNum = 企業CD
    FROM
        S_売上伝票MF WITH(NOLOCK)
    WHERE
        企業CD       = @numWSKigyoCd
    AND 企業伝票番号 = @numWSCenterFee
    AND 行番号       = 1

    /* S_売上伝票MFの作成 */
    IF @intChkNum IS NULL
    BEGIN
        /* ■INSERT■ */
        INSERT INTO
            S_売上伝票MF
            (
                 企業CD
                ,企業伝票番号
                ,行番号
                ,企業食材CD
                ,業者食材CD
                ,発注数量
                ,出荷数量
                ,売上数量
                ,店舗売上単価
                ,店舗売上金額
                ,売上単価
                ,売上金額
                ,摘要CD
                ,摘要文言
                ,ﾕｰｻﾞID
                ,更新日付
            )
        SELECT
             @numWSKigyoCd
            ,@numWSCenterFee
            ,1
            ,@varWSKigyoShokuzaiCd
            ,@varWSGyoshaShokuzaiCd
            ,0
            ,1
            ,1
            ,@numWSTenpoTanka
            ,@numWSTenpoTanka
            ,@numWSWarimodoshi
            ,@numWSWarimodoshi
            ,0
            ,''
            ,@ExecuteUserId
            ,@varSystemDateTime
    END
    ELSE
    BEGIN
        /* ■UPDATE■ */
        UPDATE
            S_売上伝票MF
        SET
             企業食材CD   = @varWSKigyoShokuzaiCd
            ,業者食材CD   = @varWSGyoshaShokuzaiCd
            ,発注数量     = 0
            ,出荷数量     = 1
            ,売上数量     = 1
            ,店舗売上単価 = @numWSTenpoTanka
            ,店舗売上金額 = @numWSTenpoTanka
            ,売上単価     = @numWSWarimodoshi
            ,売上金額     = @numWSWarimodoshi
            ,摘要CD       = 0
            ,摘要文言     = ''
            ,ﾕｰｻﾞID       = @ExecuteUserId
            ,更新日付     = @varSystemDateTime
        WHERE
            企業CD       = @numWSKigyoCd
        AND 企業伝票番号 = @numWSCenterFee
        AND 行番号       = 1
    END

    SET @intError = @@ERROR
    IF @intError <> 0
        GOTO Error_RollBack

    /* ▼▼▼売上伝票HFの存在チェック▼▼▼ */
    SET @intChkNum = NULL
    SELECT
        @intChkNum = 企業CD
    FROM
        S_売上伝票HF WITH(NOLOCK)
    WHERE
        企業CD       = @numWSKigyoCd
    AND 企業伝票番号 = @numWSCenterFee

    /* S_売上伝票HFの作成 */
    IF @intChkNum IS NULL
    BEGIN
        /* ■INSERT■ */
        INSERT INTO
            S_売上伝票HF
            (
                 企業CD
                ,企業伝票番号
                ,元企業伝票番号
                ,仕入先企業伝票番号
                ,店舗CD
                ,部門CD
                ,仕入先CD
                ,仕入先営業所CD
                ,科目CD
                ,発注日
                ,出荷日
                ,売上日
                ,検品区分
                ,伝票区分
                ,支払区分
                ,店舗伝票合計金額
                ,店舗伝票外税対象金額
                ,店舗伝票外税消費税金額
                ,伝票合計金額
                ,伝票外税対象金額
                ,伝票外税消費税金額
                ,確定日時
                ,伝票発行区分
                ,更新ﾌﾗｸﾞ
                ,備考
                ,摘要設定
                ,ﾕｰｻﾞID
                ,更新日付
            )
        SELECT
             @numWSKigyoCd
            ,@numWSCenterFee
            ,0
            ,0
            ,@numWSTenpoCd
            ,@numWSBumonCd
            ,@numWSShiiresakiCd
            ,@numWSShiiresakiEigyoCd
            ,@numWSKamokuCd
            ,''
            ,@ShoriDateTo
            ,@ShoriDateTo
            ,0
            ,1
            ,0
            ,@numWSTenpoTanka
            ,@numWSTenpoTanka
            ,@numWSTenpoTaxKingaku
            ,@numWSWarimodoshi
            ,@numWSWarimodoshi
            ,@numWSTaxKingaku
            ,@varSystemDateTime
            ,1
            ,9
            ,''
            ,0
            ,@ExecuteUserId
            ,@varSystemDateTime
    END
    ELSE
    BEGIN
        /* ■UPDATE■ */
        UPDATE
            S_売上伝票HF
        SET
             元企業伝票番号          = 0
            ,仕入先企業伝票番号      = 0
            ,店舗CD                  = @numWSTenpoCd
            ,部門CD                  = @numWSBumonCd
            ,仕入先CD                = @numWSShiiresakiCd
            ,仕入先営業所CD          = @numWSShiiresakiEigyoCd
            ,科目CD                  = @numWSKamokuCd
            ,発注日                  = ''
            ,出荷日                  = @ShoriDateTo
            ,売上日                  = @ShoriDateTo
            ,検品区分                = 0
            ,伝票区分                = 1
            ,支払区分                = 0
            ,店舗伝票合計金額        = @numWSTenpoTanka
            ,店舗伝票外税対象金額    = @numWSTenpoTanka
            ,店舗伝票外税消費税金額  = @numWSTenpoTaxKingaku
            ,伝票合計金額            = @numWSWarimodoshi
            ,伝票外税対象金額        = @numWSWarimodoshi
            ,伝票外税消費税金額      = @numWSTaxKingaku
            ,伝票発行区分            = 1
            ,更新ﾌﾗｸﾞ                = 9
            ,備考                    = ''
            ,摘要設定                = 0
            ,ﾕｰｻﾞID                  = @ExecuteUserId
            ,更新日付                = @varSystemDateTime
        WHERE
            企業CD       = @numWSKigyoCd
        AND 企業伝票番号 = @numWSCenterFee
    END

    SET @intError = @@ERROR
    IF @intError <> 0
        GOTO Error_RollBack

    /* S_仕入伝票ｻﾌﾞHFの作成 */
    IF @intChkNum IS NULL
    BEGIN
        /* ■INSERT■ */
        INSERT INTO
            S_売上伝票ｻﾌﾞHF
            (
                企業CD
                ,企業伝票番号
                ,配送ﾊﾟﾀｰﾝCD
                ,消費税率
                ,ﾋﾟｯｷﾝｸﾞ日
                ,伝票内税消費税金額
                ,店舗伝票内税消費税金額
                ,ﾕｰｻﾞID
                ,更新日付
            )
        SELECT
             @numWSKigyoCd
            ,@numWSCenterFee
            ,0
            ,@numWSTaxRate
            ,''
            ,0
            ,0
            ,@ExecuteUserId
            ,@varSystemDateTime
    END
    ELSE
    BEGIN
        /* ■UPDATE■ */
        UPDATE
            S_売上伝票ｻﾌﾞHF
        SET
             配送ﾊﾟﾀｰﾝCD            = 0
            ,消費税率               = @numWSTaxRate
            ,ﾋﾟｯｷﾝｸﾞ日              = ''
            ,伝票内税消費税金額     = 0
            ,店舗伝票内税消費税金額 = 0
            ,ﾕｰｻﾞID                 = @ExecuteUserId
            ,更新日付               = @varSystemDateTime
        WHERE
            企業CD       = @numWSKigyoCd
        AND 企業伝票番号 = @numWSCenterFee
    END

    SET @intError = @@ERROR
    IF @intError <> 0
        GOTO Error_RollBack

    /* ▼▼▼S_センターフィー伝票の存在チェック▼▼▼ */
    SET @intChkNum = NULL
    SELECT
        @intChkNum = 企業CD
    FROM
        S_ｾﾝﾀｰﾌｨｰ伝票 WITH(NOLOCK)
    WHERE
        S_ｾﾝﾀｰﾌｨｰ伝票.企業CD       = @numWSKigyoCd
    AND S_ｾﾝﾀｰﾌｨｰ伝票.企業伝票番号 = @numWSCenterFee

    /* S_ｾﾝﾀｰﾌｨｰ伝票の作成 */
    IF @intChkNum IS NULL
    BEGIN
        /* ■INSERT■ */
        INSERT INTO
            S_ｾﾝﾀｰﾌｨｰ伝票
            (
                企業CD
                ,企業伝票番号
                ,年月
                ,仕入先CD
                ,ﾕｰｻﾞID
                ,更新日付
            )
        SELECT
             @numWSKigyoCd
            ,@numWSCenterFee
            ,@ShoriYM
            ,@numWSShiiresakiCd
            ,@ExecuteUserId
            ,@varSystemDateTime
    END
    ELSE
    BEGIN
        /* ■UPDATE■ */
        UPDATE
            S_ｾﾝﾀｰﾌｨｰ伝票
        SET
             年月     = @ShoriYM
            ,仕入先CD = @numWSShiiresakiCd
            ,ﾕｰｻﾞID   = @ExecuteUserId
            ,更新日付 = @varSystemDateTime
        WHERE
            企業CD       = @numWSKigyoCd
        AND 企業伝票番号 = @numWSCenterFee
    END
    SET @intError = @@ERROR
    IF @intError <> 0
        GOTO Error_RollBack

    FETCH NEXT FROM CenterFeeDataList
    INTO @numWSKigyoCd
        ,@numWSShiiresakiCd
        ,@numWSTenpoCd
        ,@numWSBumonCd
        ,@numWSShiiresakiEigyoCd
        ,@numWSKamokuCd
        ,@numWSCenterFee
        ,@varWSKigyoShokuzaiCd
        ,@varWSGyoshaShokuzaiCd
        ,@numWSWarimodoshi
        ,@numWSTenpoTanka
END

CLOSE CenterFeeDataList
DEALLOCATE CenterFeeDataList

/***************************************************
    S_割戻計算履歴の登録
 ***************************************************/
Make_History:

INSERT INTO
    S_割戻計算履歴
    (
        計算日時
       ,企業CD
       ,仕入先CD
       ,大分類CD
       ,企業食材CD
       ,業者食材CD
       ,月度
       ,開始日
       ,終了日
       ,割戻適用レベル
       ,価格設定
       ,価格
       ,割戻単価桁数
       ,割戻単価端数処理
       ,割戻金額計算単位
       ,割戻金額端数処理
       ,ﾕｰｻﾞID
       ,更新日付
    )
SELECT
    @varSystemDateTime
   ,@KigyoCd
   ,@ShiiresakiCd
   ,大分類CD
   ,企業食材CD
   ,業者食材CD
   ,@ShoriYM
   ,@ShoriDateFrom
   ,@ShoriDateTo
   ,割戻適用レベル
   ,価格設定
   ,価格
   ,割戻単価桁数
   ,割戻単価端数処理
   ,割戻金額計算単位
   ,割戻金額端数処理
   ,@ExecuteUserId
   ,@varSystemDateTime
FROM
    WS_割戻詳細 WITH(NOLOCK)
WHERE
    WS_割戻詳細.企業CD = @KigyoCd
AND WS_割戻詳細.仕入先CD = @ShiiresakiCd
AND WS_割戻詳細.作成日時 = @varCreateDateTime
AND WS_割戻詳細.AspitID = @varAspitId
GROUP BY
    大分類CD
   ,企業食材CD
   ,業者食材CD
   ,割戻適用レベル
   ,価格設定
   ,価格
   ,割戻単価桁数
   ,割戻単価端数処理
   ,割戻金額計算単位
   ,割戻金額端数処理

SET @intError = @@ERROR
IF @intError <> 0
    GOTO Error_RollBack

COMMIT TRANSACTION		/* コミット */
RETURN 0

/* エラー時処理 */
Error_RollBack:
	ROLLBACK TRANSACTION	/* ロールバック */
	RETURN @intError
	
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO