IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[PJ_電子帳簿データ_納品明細書_仕入先]') AND OBJECTPROPERTY(id, N'IsProcedure') = 1)
    DROP PROCEDURE [dbo].[PJ_電子帳簿データ_納品明細書_仕入先]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[PJ_電子帳簿データ_納品明細書_仕入先]
    @createDateTime      VARCHAR(19)     /* 作成日時 */
    ,@userID             VARCHAR(8)      /* ﾕｰｻﾞID */
    ,@subQuery           NVARCHAR(max)   /* 対象伝票サブクエリ（企業CD、企業伝票番号） */
    ,@uriageDateTo       VARCHAR(19)     /* 検索条件の売上日(To)*/
AS
/************************************************************************
 *  オブジェクト: [PJ_電子帳簿データ_納品明細書_仕入先]
 *  機能概要    : J_電子帳簿データHF_納品明細書_仕入先・J_電子帳簿データMF_納品明細書_仕入先の作成
 *  引数        : @createDateTime : 作成日時
 *              : @userID         : ﾕｰｻﾞID
 *              : @subQuery       : 対象伝票サブクエリ（企業CD、企業伝票番号）
 *              : @uriageDateTo   : 検索条件の売上日(To)
 *  戻り値      : 0:成功、1:エラー、2:更新チェックエラー
 *  備考        : TJR080_返品明細書から呼ばれる
 *  更新履歴    : Rev 24.11.14  V2A9-868 納品明細書の改正電子帳簿保存法対応（s-1257） by 山下
 ************************************************************************/
BEGIN
    DECLARE @sqlQuery       AS NVARCHAR(MAX)  -- SQL文
    DECLARE @sqlSELECT      AS NVARCHAR(MAX)  -- SELECT句 
    DECLARE @sqlFROM        AS NVARCHAR(MAX)  -- FROM句 
    DECLARE @sqlJOIN        AS NVARCHAR(MAX)  -- JOIN句 
    DECLARE @sqlWHERE       AS NVARCHAR(MAX)  -- WHERE句 
    DECLARE @sqlParmDef     AS NVARCHAR(MAX)  -- SQLパラメータ定義
    DECLARE @intError       AS INT            -- ｴﾗｰｺｰﾄﾞ 
 

    --トランザクション
    BEGIN TRANSACTION

    /*------------------------------------------------------------------------*/
    /* 取得対象テーブルのロック                                               */
    /*------------------------------------------------------------------------*/
    -- 伝票の行ロック
    BEGIN
	    DECLARE @isUpdate   AS varchar(1)   --更新ﾌﾗｸﾞ
        SET @sqlQuery = ' SELECT @isUpdate = CASE WHEN MAX(SUB.作成日時) < MAX(入出荷予定伝票.更新日付) THEN 1 ELSE 0 END' + 
                        ' FROM (' + @subQuery + ') AS SUB' + 
                        ' LEFT JOIN S_入出荷予定伝票HF AS 入出荷予定伝票 WITH (UPDLOCK, ROWLOCK)' + 
                        ' ON SUB.企業CD = 入出荷予定伝票.企業CD' + 
                        ' AND SUB.企業伝票番号 = 入出荷予定伝票.企業伝票番号 ' + 
                        ' LEFT JOIN S_売上伝票HF AS 売上伝票 WITH (UPDLOCK, ROWLOCK)' + 
                        ' ON SUB.企業CD = 売上伝票.企業CD' + 
                        ' AND SUB.企業伝票番号 = 売上伝票.企業伝票番号 '
                        
        SET @sqlParmDef = N' @isUpdate varchar(1) OUTPUT, @subQuery NVARCHAR(max)'

        --SELECT @sqlQuery AS [SQL文],@sqlParmDef AS [SQLパラメータ定義]
        EXEC sp_executesql @sqlQuery, @sqlParmDef,@isUpdate OUTPUT, @subQuery 

        SET @intError = @@error 
        IF @intError <> 0 GOTO Error_Proc

		--更新チェック
		IF @isUpdate = '1' GOTO Update_Error_Proc
    END
    /*------------------------------------------------------------------------*/
    /* J_電子帳簿データMF_納品明細書_仕入先を登録                               */
    /*------------------------------------------------------------------------*/
    BEGIN

        -- 初期化
        SET @sqlQuery = ''
        SET @sqlParmDef = ''

        SET @sqlQuery = ' INSERT INTO J_電子帳簿データMF_納品明細書_仕入先(' + 
                        ' 企業CD' + 
                        ' ,企業伝票番号' + 
                        ' ,行番号' + 
                        ' ,企業食材CD' + 
                        ' ,業者食材CD' + 
                        ' ,発注数量' + 
                        ' ,出荷数量' + 
                        ' ,売上数量' + 
                        ' ,売上単価' + 
                        ' ,店舗売上単価' + 
                        ' ,売上金額' + 
                        ' ,店舗売上金額' + 
                        ' ,出荷明細備考' + 
                        ' ,摘要文言' + 
                        ' ,消費税区分' + 
                        ' ,消費税率区分' + 
                        ' ,税抜単価' + 
                        ' ,店舗税抜単価' + 
                        ' ,単価消費税' + 
                        ' ,店舗単価消費税' + 
                        ' ,MST_企業食材名称' + 
                        ' ,MST_業者食材名称' + 
                        ' ,MST_規格' + 
                        ' ,MST_入数' + 
                        ' ,MST_発注単位' + 
                        ' ,MST_単価単位 )' + 
                        ' SELECT' +
                        '  ISNULL(入出荷MF.企業CD,売上MF.企業CD) AS 企業CD' + 
                        ' ,ISNULL(入出荷MF.企業伝票番号,売上MF.企業伝票番号) AS 企業伝票番号' + 
                        ' ,ISNULL(入出荷MF.行番号,売上MF.行番号) AS 行番号' + 
                        ' ,ISNULL(入出荷MF.企業食材CD,売上MF.企業食材CD) AS 企業食材CD' + 
                        ' ,ISNULL(入出荷MF.業者食材CD,売上MF.業者食材CD) AS 業者食材CD' + 
                        ' ,ISNULL(入出荷MF.発注数量,売上MF.発注数量) AS 発注数量' + 
                        ' ,ISNULL(入出荷MF.出荷数量,売上MF.出荷数量) AS 出荷数量' + 
                        ' ,ISNULL(入出荷MF.仕入数量,売上MF.売上数量) AS 売上数量' + 
                        ' ,ISNULL(入出荷MF.仕入単価,売上MF.売上単価) AS 売上単価' + 
                        ' ,ISNULL(入出荷MF.店舗仕入単価,売上MF.店舗売上単価) AS 店舗売上単価' + 
                        ' ,ISNULL(入出荷MF.仕入金額,売上MF.売上金額) AS 売上金額' + 
                        ' ,ISNULL(入出荷MF.店舗仕入金額,売上MF.店舗売上金額) AS 店舗売上金額' + 
                        ' ,ISNULL(S_伝票明細備考_入出荷.明細備考,S_伝票明細備考_売上.明細備考) AS 明細備考' + 
                        ' ,ISNULL(入出荷MF.摘要文言,売上MF.摘要文言) AS 摘要文言' + 
                        ' ,ISNULL(入出荷MF.消費税区分,売上MF.消費税区分) AS 消費税区分' + 
                        ' ,ISNULL(入出荷MF.消費税率区分,売上MF.消費税率区分) AS 消費税率区分' + 
                        ' ,ISNULL(入出荷MF.税抜単価,売上MF.税抜単価) AS 税抜単価' + 
                        ' ,ISNULL(入出荷MF.店舗税抜単価,売上MF.店舗税抜単価) AS 店舗税抜単価' + 
                        ' ,ISNULL(入出荷MF.単価消費税,売上MF.単価消費税) AS 単価消費税' + 
                        ' ,ISNULL(入出荷MF.店舗単価消費税,売上MF.店舗単価消費税) AS 店舗単価消費税' + 
                        ' ,ISNULL(M_企業食材_入出荷.企業食材名称,M_企業食材_売上.企業食材名称) AS MST_企業食材名称' + 
                        ' ,ISNULL(M_業者企業食材_入出荷.業者食材名称,M_業者企業食材_売上.業者食材名称) AS MST_業者食材名称' + 
                        ' ,ISNULL(M_業者企業食材_入出荷.規格,M_業者企業食材_売上.規格) AS MST_規格' + 
                        ' ,ISNULL(ISNULL(M_業者企業食材_入出荷.発注入数,M_業者企業食材_売上.発注入数), ISNULL(S_ﾄｰﾎｰ_入出荷.発注単位,S_ﾄｰﾎｰ_売上.発注単位)) AS MST_入数' + 
                        ' ,ISNULL(M_業者企業食材_入出荷.発注単位,M_業者企業食材_売上.発注単位) AS MST_発注単位' + 
                        ' ,ISNULL(M_業者企業食材_入出荷.単価単位,M_業者企業食材_売上.単価単位) AS MST_単価単位' + 
                        ' FROM (' + @subQuery + ') AS SUB' +
                        ' INNER JOIN [M_仕入先] WITH (NOLOCK)' + 
                        ' ON M_仕入先.仕入先CD = SUB.仕入先CD' + 
						--入出荷予定伝票
						' LEFT JOIN S_入出荷予定伝票HF AS 入出荷HF WITH (NOLOCK)' + 
                        ' ON SUB.企業CD = 入出荷HF.企業CD' + 
                        ' AND SUB.企業伝票番号 = 入出荷HF.企業伝票番号 ' + 
                        ' AND M_仕入先.電子帳簿利用開始年月_納品明細書 <= 入出荷HF.精算仕入日' +
                        ' LEFT JOIN S_入出荷予定伝票MF AS 入出荷MF WITH (NOLOCK)' + 
                        ' ON SUB.企業CD = 入出荷MF.企業CD' + 
                        ' AND SUB.企業伝票番号 = 入出荷MF.企業伝票番号 ' + 
                        ' LEFT JOIN [S_伝票明細備考] AS S_伝票明細備考_入出荷 WITH (NOLOCK)' + 
                        ' ON SUB.企業CD = S_伝票明細備考_入出荷.企業CD' + 
                        ' AND SUB.企業伝票番号 = S_伝票明細備考_入出荷.企業伝票番号' + 
                        ' AND 入出荷MF.行番号 = S_伝票明細備考_入出荷.行番号' + 
                        ' LEFT JOIN [M_企業食材] AS M_企業食材_入出荷 WITH (NOLOCK)' + 
                        ' ON SUB.企業CD = M_企業食材_入出荷.企業CD' + 
                        ' AND 入出荷MF.企業食材CD = M_企業食材_入出荷.企業食材CD' + 
                        ' LEFT LOOP JOIN [M_業者企業食材] AS M_業者企業食材_入出荷 WITH (NOLOCK)' + 
                        ' ON SUB.企業CD = M_業者企業食材_入出荷.企業CD' + 
                        ' AND 入出荷MF.企業食材CD = M_業者企業食材_入出荷.企業食材CD' + 
                        ' AND SUB.仕入先CD = M_業者企業食材_入出荷.業者CD' + 
                        ' AND 入出荷MF.企業食材CD = M_業者企業食材_入出荷.企業食材CD' + 
                        ' LEFT JOIN [S_ﾄｰﾎｰ発注伝票付加情報MF] AS S_ﾄｰﾎｰ_入出荷 WITH (NOLOCK)' + 
                        ' ON SUB.企業CD = S_ﾄｰﾎｰ_入出荷.企業CD' + 
                        ' AND SUB.企業伝票番号 = S_ﾄｰﾎｰ_入出荷.企業伝票番号' + 
                        ' AND 入出荷MF.行番号 = S_ﾄｰﾎｰ_入出荷.行番号' + 
                        ' AND RTRIM(LTRIM([S_ﾄｰﾎｰ_入出荷].[発注単位])) <> ''''' + 
						--売上売上
                        ' LEFT JOIN S_売上伝票HF AS 売上HF WITH (NOLOCK)' + 
                        ' ON SUB.企業CD = 売上HF.企業CD' + 
                        ' AND SUB.企業伝票番号 = 売上HF.企業伝票番号 ' +
                        ' AND M_仕入先.電子帳簿利用開始年月_納品明細書 <= 売上HF.売上日' +
                        ' LEFT JOIN S_売上伝票MF AS 売上MF WITH (NOLOCK)' + 
                        ' ON SUB.企業CD = 売上MF.企業CD' + 
                        ' AND SUB.企業伝票番号 = 売上MF.企業伝票番号 ' +
                        ' LEFT JOIN [S_伝票明細備考] AS S_伝票明細備考_売上 WITH (NOLOCK)' + 
                        ' ON SUB.企業CD = S_伝票明細備考.企業CD' + 
                        ' AND SUB.企業伝票番号 = S_伝票明細備考_売上.企業伝票番号' + 
                        ' AND 売上MF.行番号 = S_伝票明細備考_売上.行番号' + 
                        ' LEFT JOIN [M_企業食材] AS M_企業食材_売上 WITH (NOLOCK)' + 
                        ' ON SUB.企業CD = M_企業食材_売上.企業CD' + 
                        ' AND 売上MF.企業食材CD = M_企業食材_売上.企業食材CD' + 
                        ' LEFT LOOP JOIN [M_業者企業食材] AS M_業者企業食材_売上 WITH (NOLOCK)' + 
                        ' ON SUB.企業CD = M_業者企業食材_売上.企業CD' + 
                        ' AND 売上MF.企業食材CD = M_業者企業食材_売上.企業食材CD' + 
                        ' AND SUB.仕入先CD = M_業者企業食材_売上.業者CD' + 
                        ' AND 売上MF.企業食材CD = M_業者企業食材_売上.企業食材CD' + 
                        ' LEFT JOIN [S_ﾄｰﾎｰ発注伝票付加情報MF] AS S_ﾄｰﾎｰ_売上 WITH (NOLOCK)' + 
                        ' ON SUB.企業CD = S_ﾄｰﾎｰ_売上.企業CD' + 
                        ' AND SUB.企業伝票番号 = S_ﾄｰﾎｰ_売上.企業伝票番号' + 
                        ' AND 売上MF.行番号 = S_ﾄｰﾎｰ_売上.行番号' + 
                        ' AND RTRIM(LTRIM([S_ﾄｰﾎｰ_売上].[発注単位])) <> ''''' + 
                        ' WHERE' +  
                        ' NOT EXISTS (SELECT J_電子帳簿データ.*' +
                        ' FROM J_電子帳簿データHF_納品明細書_仕入先 AS J_電子帳簿データ' + 
                        ' WHERE J_電子帳簿データ.企業CD = SUB.企業CD' + 
                        ' AND J_電子帳簿データ.企業伝票番号 = SUB.企業伝票番号 ) '


        SET @intError = 0

        SET @sqlParmDef =  N'@subQuery NVARCHAR(max)'

        --SELECT @sqlQuery AS [SQL文],@sqlParmDef AS [SQLパラメータ定義]
        EXEC sp_executesql @sqlQuery, @sqlParmDef, @subQuery

        SET @intError = @@error 
        IF @intError <> 0 GOTO Error_Proc

    END


    IF @@error <> 0
        GOTO Error_Proc
    ELSE
        --コミット
        COMMIT TRANSACTION

    RETURN 0

END

/* エラー時処理 */
Error_Proc:
    --ロールバック
    ROLLBACK TRANSACTION
    RETURN 1

	
/* 更新チェックエラー時処理 */
Update_Error_Proc:
    --ロールバック
    ROLLBACK TRANSACTION
    RETURN 2

GO
