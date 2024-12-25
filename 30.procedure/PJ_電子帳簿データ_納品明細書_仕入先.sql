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
    ,@getTable           INT             /* 取得テーブル（0:S_売上伝票、1:S_入出荷予定伝票）*/
    ,@uriageDateTo       VARCHAR(19)     /* 検索条件の売上日(To)*/
AS
/************************************************************************
 *  オブジェクト: [PJ_電子帳簿データ_納品明細書_仕入先]
 *  機能概要    : J_電子帳簿データHF_納品明細書_仕入先・J_電子帳簿データMF_納品明細書_仕入先の作成
 *  引数        : @createDateTime : 作成日時
 *              : @userID         : ﾕｰｻﾞID
 *              : @subQuery       : 対象伝票サブクエリ（企業CD、企業伝票番号）
 *              : @getTable       : 取得テーブル（0:S_売上伝票、1:S_入出荷予定伝票）
 *  戻り値      : 0:成功、1:エラー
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
    DECLARE @tableHF        AS VARCHAR(20)    -- 対象HFテーブル
    DECLARE @tableMF        AS VARCHAR(20)    -- 対象MFテーブル
    DECLARE @uriageDay      AS VARCHAR(20)    -- S_売上伝票→売上日、S_入出荷予定伝票→精算仕入日
 

    --トランザクション
    BEGIN TRANSACTION

    IF @getTable = 0
        BEGIN
            SET @tableHF  = 'S_売上伝票HF'
            SET @tableMF  = 'S_売上伝票MF'
        END
    ELSE
        BEGIN
            SET @tableHF  = 'S_入出荷予定伝票HF'
            SET @tableMF  = 'S_入出荷予定伝票MF'
        END

    /*------------------------------------------------------------------------*/
    /* 取得対象テーブルのロック                                               */
    /*------------------------------------------------------------------------*/
    -- 伝票の行ロック
    BEGIN
        SET @sqlQuery = ' SELECT HF.*' + 
                        ' FROM ' + @tableHF + ' AS HF WITH (UPDLOCK, ROWLOCK)' + 
                        ' INNER JOIN (' + @subQuery + ') AS SUB' + 
                        ' ON HF.企業CD = SUB.企業CD' + 
                        ' AND HF.企業伝票番号 = SUB.企業伝票番号 '
                        
        SET @sqlParmDef = N' @tableHF VARCHAR(20)'
        SET @sqlParmDef = @sqlParmDef + N' ,@subQuery NVARCHAR(max)'

        --SELECT @sqlQuery AS [SQL文],@sqlParmDef AS [SQLパラメータ定義]
        EXEC sp_executesql @sqlQuery, @sqlParmDef, @tableHF, @subQuery 

        SET @intError = @@error 
        IF @intError <> 0 GOTO Error_Proc
    END

    /*------------------------------------------------------------------------*/
    /* J_電子帳簿データMF_納品明細書_仕入先を登録                               */
    /*------------------------------------------------------------------------*/
    BEGIN
    DECLARE @uriageQty        AS VARCHAR(20)    -- S_売上伝票→売上数量、S_入出荷予定伝票→仕入数量
    DECLARE @uriagePrice      AS VARCHAR(20)    -- S_売上伝票→売上単価、S_入出荷予定伝票→仕入単価
    DECLARE @uriageTenpoPrice AS VARCHAR(20)    -- S_売上伝票→店舗売上単価、S_入出荷予定伝票→店舗仕入単価
    DECLARE @uriageMoney      AS VARCHAR(20)    -- S_売上伝票→売上金額、S_入出荷予定伝票→仕入金額
    DECLARE @uriageTenpoMoney AS VARCHAR(20)    -- S_売上伝票→店舗売上金額、S_入出荷予定伝票→店舗仕入金額

        -- 初期化
        SET @sqlQuery = ''
        SET @sqlParmDef = ''
        
        IF @getTable = 0
            BEGIN
                SET @uriageQty        = '売上数量'
                SET @uriagePrice      = '売上単価'
                SET @uriageTenpoPrice = '店舗売上単価'
                SET @uriageMoney      = '売上金額'
                SET @uriageTenpoMoney = '店舗売上金額'
                SET @uriageDay        = '売上日'
            END
        ELSE
            BEGIN
                SET @uriageQty        = '仕入数量'
                SET @uriagePrice      = '仕入単価'
                SET @uriageTenpoPrice = '店舗仕入単価'
                SET @uriageMoney      = '仕入金額'
                SET @uriageTenpoMoney = '店舗仕入金額'
                SET @uriageDay        = '精算仕入日'
            END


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
                        '  MF.企業CD' + 
                        ' ,MF.企業伝票番号' + 
                        ' ,MF.行番号' + 
                        ' ,MF.企業食材CD' + 
                        ' ,MF.業者食材CD' + 
                        ' ,MF.発注数量' + 
                        ' ,MF.出荷数量' + 
                        ' ,MF.' + @uriageQty + ' AS 売上数量' + 
                        ' ,MF.' + @uriagePrice + ' AS 売上単価' + 
                        ' ,MF.' + @uriageTenpoPrice + ' AS 店舗売上単価' + 
                        ' ,MF.' + @uriageMoney + ' AS 売上金額' + 
                        ' ,MF.' + @uriageTenpoMoney + ' AS 店舗売上金額' + 
                        ' ,S_伝票明細備考.明細備考' + 
                        ' ,MF.摘要文言' + 
                        ' ,MF.消費税区分' + 
                        ' ,MF.消費税率区分' + 
                        ' ,MF.税抜単価' + 
                        ' ,MF.店舗税抜単価' + 
                        ' ,MF.単価消費税' + 
                        ' ,MF.店舗単価消費税' + 
                        ' ,M_企業食材.企業食材名称 AS MST_企業食材名称' + 
                        ' ,M_業者企業食材.業者食材名称 AS MST_業者食材名称' + 
                        ' ,M_業者企業食材.規格 AS MST_規格' + 
                        ' ,ISNULL(M_業者企業食材.発注入数, S_ﾄｰﾎｰ発注伝票付加情報MF.発注単位) AS MST_入数' + 
                        ' ,M_業者企業食材.発注単位 AS MST_発注単位' + 
                        ' ,M_業者企業食材.単価単位 AS MST_単価単位' + 
                        ' FROM ' + @tableHF + ' AS HF' +
                        ' LEFT JOIN ' + @tableMF + ' AS MF WITH (NOLOCK)' + 
                        ' ON MF.企業CD = HF.企業CD' + 
                        ' AND MF.企業伝票番号 = HF.企業伝票番号' + 
                        ' INNER JOIN (' + @subQuery + ') AS SUB' + 
                        ' ON MF.企業CD = SUB.企業CD' + 
                        ' AND MF.企業伝票番号 = SUB.企業伝票番号' +  
                        ' LEFT JOIN [S_伝票明細備考] WITH (NOLOCK)' + 
                        ' ON S_伝票明細備考.企業CD = MF.企業CD' + 
                        ' AND S_伝票明細備考.企業伝票番号 = MF.企業伝票番号' + 
                        ' AND S_伝票明細備考.行番号 = MF.行番号' + 
                        ' LEFT JOIN [M_企業食材] WITH (NOLOCK)' + 
                        ' ON MF.企業CD = M_企業食材.企業CD' + 
                        ' AND MF.企業食材CD = M_企業食材.企業食材CD' + 
                        ' LEFT LOOP JOIN [M_業者企業食材] WITH (NOLOCK)' + 
                        ' ON HF.企業CD = M_業者企業食材.企業CD' + 
                        ' AND MF.企業食材CD = M_業者企業食材.企業食材CD' + 
                        ' AND HF.仕入先CD = M_業者企業食材.業者CD' + 
                        ' AND MF.企業食材CD = M_業者企業食材.企業食材CD' + 
                        ' LEFT JOIN [S_ﾄｰﾎｰ発注伝票付加情報MF] WITH (NOLOCK)' + 
                        ' ON HF.企業CD = S_ﾄｰﾎｰ発注伝票付加情報MF.企業CD' + 
                        ' AND HF.企業伝票番号 = S_ﾄｰﾎｰ発注伝票付加情報MF.企業伝票番号' + 
                        ' AND MF.行番号 = S_ﾄｰﾎｰ発注伝票付加情報MF.行番号' + 
                        ' AND RTRIM(LTRIM([S_ﾄｰﾎｰ発注伝票付加情報MF].[発注単位])) <> ''''' + 
                        ' INNER JOIN [M_仕入先] WITH (NOLOCK)' + 
                        ' ON M_仕入先.仕入先CD = HF.仕入先CD' + 
                        ' WHERE' +  
                        ' M_仕入先.電子帳簿利用開始年月_納品明細書 <= HF.' + @uriageDay +
                        ' AND NOT EXISTS (SELECT J_電子帳簿データ.*' +
                        ' FROM J_電子帳簿データHF_納品明細書_仕入先 AS J_電子帳簿データ' + 
                        ' WHERE J_電子帳簿データ.企業CD = SUB.企業CD' + 
                        ' AND J_電子帳簿データ.企業伝票番号 = SUB.企業伝票番号 ) '

        IF @getTable = 0
            BEGIN
                SET @sqlQuery = @sqlQuery + ' AND HF.出荷確定フラグ <> 1 '
            END


        SET @intError = 0

        SET @sqlParmDef = N'@uriageQty varchar(20)'
        SET @sqlParmDef = @sqlParmDef + N',@uriagePrice varchar(20)'
        SET @sqlParmDef = @sqlParmDef + N',@uriageTenpoPrice varchar(20)'
        SET @sqlParmDef = @sqlParmDef + N',@uriageMoney varchar(20)'
        SET @sqlParmDef = @sqlParmDef + N',@uriageTenpoMoney varchar(20)'
        SET @sqlParmDef = @sqlParmDef + N',@tableHF varchar(20)'
        SET @sqlParmDef = @sqlParmDef + N',@tableMF varchar(20)'
        SET @sqlParmDef = @sqlParmDef + N',@subQuery NVARCHAR(max)'

        --SELECT @sqlQuery AS [SQL文],@sqlParmDef AS [SQLパラメータ定義]
        EXEC sp_executesql @sqlQuery, @sqlParmDef, @uriageQty
                                                 , @uriagePrice
                                                 , @uriageTenpoPrice
                                                 , @uriageMoney
                                                 , @uriageTenpoMoney
                                                 , @tableHF
                                                 , @tableMF
                                                 , @subQuery
        SET @intError = @@error 
        IF @intError <> 0 GOTO Error_Proc

    END
    /*------------------------------------------------------------------------*/
    /* J_電子帳簿データHF_納品明細書_仕入先を登録                               */
    /*------------------------------------------------------------------------*/
    
    BEGIN
    DECLARE @tableSUB       AS VARCHAR(25)    -- 対象サブテーブル
    DECLARE @nouhinDay      AS VARCHAR(20)    -- S_売上伝票→出荷日、S_入出荷予定伝票→仕入日
	DECLARE @bikou          AS VARCHAR(20)    -- S_売上伝票→備考、S_入出荷予定伝票→''

        -- 初期化
        SET @sqlQuery = ''
        SET @sqlParmDef = ''

        IF @getTable = 0
            BEGIN
                SET @tableSUB  = 'S_売上伝票ｻﾌﾞHF'
                SET @uriageDay = '売上日'
                SET @nouhinDay = '出荷日'
                SET @bikou     = 'HF.備考'
            END
        ELSE
            BEGIN
                SET @tableSUB  = 'S_入出荷予定伝票ｻﾌﾞHF'
                SET @uriageDay = '精算仕入日'
                SET @nouhinDay = '仕入日'
                SET @bikou     = ''''''
            END
        

        SET @sqlQuery = ' INSERT INTO J_電子帳簿データHF_納品明細書_仕入先(' + 
                        ' 企業CD' + 
                        ' ,企業伝票番号' + 
                        ' ,伝票区分' + 
                        ' ,店舗CD' + 
                        ' ,部門CD' + 
                        ' ,仕入先CD' + 
                        ' ,営業所CD' + 
                        ' ,科目CD' + 
                        ' ,売上日' + 
                        ' ,発注日' + 
                        ' ,納品日' + 
                        ' ,備考' + 
                        ' ,返品元年月' + 
                        ' ,消費税率' + 
                        ' ,消費税率_軽減' + 
                        ' ,改訂番号' + 
                        ' ,ﾕｰｻﾞID' + 
                        ' ,更新日付' + 
                        ' ,店舗伝票合計金額' + 
                        ' ,店舗伝票外税対象金額' + 
                        ' ,店舗伝票外税消費税金額' + 
                        ' ,伝票合計金額' + 
                        ' ,伝票外税対象金額' + 
                        ' ,伝票外税消費税金額' + 
                        ' ,MST_企業名' + 
                        ' ,MST_店舗名' + 
                        ' ,MST_部門名' + 
                        ' ,MST_仕入先名' + 
                        ' ,MST_営業所名' + 
                        ' ,MST_科目名' + 
                        ' ,MST_納品先名' + 
                        ' ,MST_納品先住所' + 
                        ' ,MST_適格請求書発行事業者番号' + 
                        ' ,MST_消費税計算方法区分' + 
                        ' ,MST_消費税計算区分' + 
                        ' ,MST_FCｵｰﾅｰ企業優先ﾌﾗｸﾞ' + 
                        ' ,MST_FCｵｰﾅｰ企業CD' + 
                        ' ,MST_FCｵｰﾅｰ企業名 )' + 
                        ' SELECT' +
                        '  HF.企業CD' +
                        ' ,HF.企業伝票番号' +
                        ' ,HF.伝票区分' +
                        ' ,HF.店舗CD' +
                        ' ,HF.部門CD' +
                        ' ,HF.仕入先CD' +
                        ' ,HF.仕入先営業所CD' +
                        ' ,HF.科目CD' +
                        ' ,HF.' + @uriageDay + ' AS 売上日' + 
                        ' ,HF.発注日' + 
                        ' ,HF.' + @nouhinDay + ' AS 納品日' + 
                        ' ,' + @bikou + ' AS 備考' +
                        ' ,HF.返品元年月' +
                        ' ,ｻﾌﾞHF.消費税率' +
                        ' ,ｻﾌﾞHF.消費税率_軽減' +
                        ' ,1 AS 改訂番号' +
                        ' ,' + @userID + ' AS ﾕｰｻﾞID' +
                        ' ,''' + @createDateTime + ''' AS 更新日付' + 
                        ' ,HF.店舗伝票合計金額' +
                        ' ,HF.店舗伝票外税対象金額' +
                        ' ,HF.店舗伝票外税消費税金額' +
                        ' ,HF.伝票合計金額' +
                        ' ,HF.伝票外税対象金額' +
                        ' ,HF.伝票外税消費税金額' +
                        ' ,ISNULL(M_取引設定.企業表示名称, M_企業.企業名称) AS MST_仕入先名' + 
                        ' ,M_店舗.店舗名称 AS MST_店舗名' + 
                        ' ,M_部門.部門名称 AS MST_部門名称' + 
                        ' ,M_仕入先.仕入先名称 AS MST_仕入先名' +  
                        ' ,ISNULL(M_取引設定_営業所情報.営業所名称, M_仕入先営業所.営業所名称) AS MST_営業所名' + 
                        ' ,M_科目.科目名称 AS MST_科目名称' + 
                        ' ,CONCAT(M_発注基本.納品先使用フラグ , M_納品先.納品先名称) AS MST_納品先名' + 
                        ' ,CONCAT(M_発注基本.納品先使用フラグ , M_納品先.納品先住所) AS MST_納品先住所' + 
						' ,CASE' +
						'       WHEN [M_企業仕入先].[消費税計算区分] = 1' +
						'            AND [M_企業仕入先].[適格請求書発行事業者登録番号出力区分] = 3' +
						'            AND [M_FC管理].[企業CD] IS NULL AND [M_FC管理].[FCｵｰﾅｰ企業CD] IS NULL' +
						'            AND [M_FC管理2023].[企業CD] IS NULL AND [M_FC管理2023].[FCｵｰﾅｰ企業CD] IS NULL THEN' +
						'              CASE WHEN HF.' + @uriageDay + ' >= M_企業仕入先.企業発行適格請求書_新事業者区分開始日 THEN' +
						'                        CASE WHEN M_企業仕入先.企業発行適格請求書_新事業者区分 = 1 THEN' +
						'                                  CASE' +
						'                                       WHEN ''' + @uriageDateTo + ''' >= M_企業仕入先.企業発行適格請求書_事業者登録番号出力適用日 THEN M_企業仕入先.企業発行適格請求書_仕入先登録番号' +
						'                                       ELSE '''' ' +
						'                                  END' +
						'                             WHEN M_企業仕入先.企業発行適格請求書_新事業者区分 = 2 THEN '''' ' +
						'                             WHEN M_企業仕入先.企業発行適格請求書_新事業者区分 = 0 THEN' +
						'                                  CASE WHEN HF.' + @uriageDay + ' >= M_仕入先.新事業者区分開始日 THEN' +
						'                                            CASE' +
						'                                                 WHEN M_仕入先.新事業者区分 = 1 AND ''' + @uriageDateTo + ''' >= M_仕入先.事業者登録番号出力適用日 THEN M_仕入先.適格請求書発行事業者登録番号' +
						'                                                 ELSE ''''' +
						'                                            END' +
						'                                       ELSE' +
						'                                            CASE' +
						'                                                 WHEN M_仕入先.事業者区分 = 1 AND ''' + @uriageDateTo + ''' >= M_仕入先.事業者登録番号出力適用日 THEN M_仕入先.適格請求書発行事業者登録番号' +
						'                                                 ELSE ''''' +
						'                                            END' +
						'                                  END' +
						'                        END' +
						'                   ELSE' +
						'                        CASE WHEN M_企業仕入先.企業発行適格請求書_事業者区分 = 1 THEN' +
						'                                  CASE' +
						'                                       WHEN ''' + @uriageDateTo + ''' >= M_企業仕入先.企業発行適格請求書_事業者登録番号出力適用日 THEN M_企業仕入先.企業発行適格請求書_仕入先登録番号' +
						'                                       ELSE '''' ' +
						'                                  END' +
						'                             WHEN M_企業仕入先.企業発行適格請求書_事業者区分 = 2 THEN '''' ' +
						'                             WHEN M_企業仕入先.企業発行適格請求書_事業者区分 = 0 THEN' +
						'                                  CASE WHEN HF.' + @uriageDay + ' >= M_仕入先.新事業者区分開始日 THEN' +
						'                                            CASE' +
						'                                                 WHEN M_仕入先.新事業者区分 = 1 AND ''' + @uriageDateTo + ''' >= M_仕入先.事業者登録番号出力適用日 THEN M_仕入先.適格請求書発行事業者登録番号' +
						'                                                 ELSE ''''' +
						'                                            END' +
						'                                       ELSE' +
						'                                            CASE' +
						'                                                 WHEN M_仕入先.事業者区分 = 1 AND ''' + @uriageDateTo + ''' >= M_仕入先.事業者登録番号出力適用日 THEN M_仕入先.適格請求書発行事業者登録番号' +
						'                                                 ELSE ''''' +
						'                                            END' +
						'                                  END' +
						'                        END' +
						'              END' +
						'       ELSE '''' ' +
						'  END AS MST_適格請求書発行事業者番号' +
                        ' ,M_企業仕入先.消費税計算方法区分 AS MST_消費税計算方法区分' + 
                        ' ,M_企業仕入先.消費税計算区分 AS MST_消費税計算区分' + 
                        ' ,M_取引設定.FCｵｰﾅｰ企業名称表示区分 AS MST_FCｵｰﾅｰ企業優先ﾌﾗｸﾞ' + 
                        ' ,M_店舗.FCｵｰﾅｰ企業CD AS MST_FCｵｰﾅｰ企業CD' + 
                        ' ,M_企業.企業名称 AS MST_FCｵｰﾅｰ企業名' + 
                        ' FROM ' + @tableHF + ' AS HF' +
                        ' INNER JOIN (' + @subQuery + ') AS SUB' + 
                        ' ON HF.企業CD = SUB.企業CD' + 
                        ' AND HF.企業伝票番号 = SUB.企業伝票番号' + 
                        ' LEFT JOIN ' + @tableSUB + ' AS ｻﾌﾞHF WITH (NOLOCK)' + 
                        ' ON ｻﾌﾞHF.企業CD = HF.企業CD' + 
                        ' AND ｻﾌﾞHF.企業伝票番号 = HF.企業伝票番号' + 
                        ' LEFT JOIN [M_取引設定] WITH (NOLOCK)' + 
                        ' ON HF.企業CD = M_取引設定.企業CD' + 
                        ' AND HF.仕入先CD = M_取引設定.仕入先CD' + 
                        ' INNER JOIN [M_企業] WITH (NOLOCK)' + 
                        ' ON M_企業.企業CD = HF.企業CD' + 
                        ' INNER JOIN [M_店舗] WITH (NOLOCK)' + 
                        ' ON M_店舗.企業CD = HF.企業CD' + 
                        ' AND M_店舗.店舗CD = HF.店舗CD' + 
                        ' LEFT JOIN [M_部門] WITH (NOLOCK)' + 
                        ' ON M_部門.企業CD = HF.企業CD' + 
                        ' AND M_部門.店舗CD = HF.店舗CD' + 
                        ' AND M_部門.部門CD = HF.部門CD' + 
                        ' INNER JOIN [M_仕入先] WITH (NOLOCK)' + 
                        ' ON M_仕入先.仕入先CD = HF.仕入先CD' + 
                        ' LEFT JOIN [M_取引設定_営業所情報] WITH (NOLOCK)' + 
                        ' ON HF.企業CD = M_取引設定_営業所情報.企業CD' + 
                        ' AND HF.仕入先CD = M_取引設定_営業所情報.仕入先CD' + 
                        ' AND HF.仕入先営業所CD = M_取引設定_営業所情報.営業所CD' + 
                        ' LEFT JOIN [M_仕入先営業所] WITH (NOLOCK)' + 
                        ' ON HF.仕入先CD = M_仕入先営業所.仕入先CD' + 
                        ' AND HF.仕入先営業所CD = M_仕入先営業所.営業所CD' + 
                        ' INNER JOIN [M_科目] WITH (NOLOCK)' + 
                        ' ON M_科目.企業CD = HF.企業CD' + 
                        ' AND M_科目.科目CD = HF.科目CD' + 
                        ' LEFT JOIN [M_発注基本] WITH (NOLOCK)' + 
                        ' ON HF.企業CD = M_発注基本.企業CD' + 
                        ' LEFT JOIN [M_納品先部門関連付け] WITH (NOLOCK)' + 
                        ' ON HF.企業CD = M_納品先部門関連付け.企業CD' + 
                        ' AND HF.店舗CD = M_納品先部門関連付け.店舗CD' + 
                        ' AND HF.部門CD = M_納品先部門関連付け.部門CD' + 
                        ' LEFT JOIN [M_納品先] WITH (NOLOCK)' + 
                        ' ON M_納品先部門関連付け.企業CD = M_納品先.企業CD' + 
                        ' AND M_納品先部門関連付け.納品先CD = M_納品先.納品先CD' + 
                        ' INNER JOIN [M_企業仕入先] WITH (NOLOCK)' + 
                        ' ON M_企業仕入先.企業CD = HF.企業CD' + 
                        ' AND M_企業仕入先.仕入先CD = HF.仕入先CD' + 
                        ' LEFT JOIN M_FC管理 WITH (NOLOCK)' + 
                        ' ON HF.企業CD = M_FC管理.FCｵｰﾅｰ企業CD' + 
                        ' LEFT JOIN M_FC管理2023 WITH (NOLOCK)' + 
                        ' ON HF.企業CD = M_FC管理2023.FCｵｰﾅｰ企業CD' + 
                        ' WHERE' + 
                        ' M_仕入先.電子帳簿利用開始年月_納品明細書 <= HF.' + @uriageDay +
                        ' AND NOT EXISTS (SELECT J_電子帳簿データ.*' +
                        ' FROM J_電子帳簿データHF_納品明細書_仕入先 AS J_電子帳簿データ' + 
                        ' WHERE J_電子帳簿データ.企業CD = SUB.企業CD' + 
                        ' AND J_電子帳簿データ.企業伝票番号 = SUB.企業伝票番号 ) '

        IF @getTable = 0
            BEGIN
                SET @sqlQuery = @sqlQuery + ' AND HF.出荷確定フラグ <> 1 '
            END

        SET @intError = 0

        SET @sqlParmDef = N'@uriageDay varchar(20)'
        SET @sqlParmDef = @sqlParmDef + N',@nouhinDay varchar(20)'
        SET @sqlParmDef = @sqlParmDef + N',@userID varchar(8)'
        SET @sqlParmDef = @sqlParmDef + N',@createDateTime varchar(19)'
        SET @sqlParmDef = @sqlParmDef + N',@uriageDateTo varchar(19)'
        SET @sqlParmDef = @sqlParmDef + N',@tableHF VARCHAR(20)'
        SET @sqlParmDef = @sqlParmDef + N',@subQuery NVARCHAR(max)'
        SET @sqlParmDef = @sqlParmDef + N',@tableSUB VARCHAR(20)'

        --SELECT @sqlQuery AS [SQL文],@sqlParmDef AS [SQLパラメータ定義]
        EXEC sp_executesql @sqlQuery, @sqlParmDef, @uriageDay
                                                 , @nouhinDay
                                                 , @userID
                                                 , @createDateTime
												 , @uriageDateTo
                                                 , @tableHF
                                                 , @subQuery
                                                 , @tableSUB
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

GO
