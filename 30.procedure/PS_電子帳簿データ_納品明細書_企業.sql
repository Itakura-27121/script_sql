IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[PS_電子帳簿データ_納品明細書_企業]') AND OBJECTPROPERTY(id, N'IsProcedure') = 1)
    DROP PROCEDURE [dbo].[PS_電子帳簿データ_納品明細書_企業]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[PS_電子帳簿データ_納品明細書_企業]
    @createDateTime      VARCHAR(19)     /* 作成日時 */
    ,@userID             VARCHAR(8)      /* ﾕｰｻﾞID */
    ,@subQuery           NVARCHAR(max)   /* 対象伝票サブクエリ（企業CD、企業伝票番号） */
AS
/************************************************************************
 *  オブジェクト: [PS_電子帳簿データ_納品明細書_企業]
 *  機能概要    : S_電子帳簿データHF_納品明細書_企業・S_電子帳簿データMF_納品明細書_企業の作成
 *  引数        : @createDateTime : 作成日時
 *              : @userID         : ﾕｰｻﾞID
 *              : @subQuery       : 対象伝票サブクエリ（企業CD、企業伝票番号）
 *  戻り値      : 0:成功、1:エラー
 *  備考        : TSR140_納品/返品明細書、TKP110_買掛締から呼ばれる
 *  更新履歴    : Rev 24.10.28  V2A9-868 納品明細書の改正電子帳簿保存法対応（s-1257） by 山下
 ************************************************************************/
BEGIN
    DECLARE @sqlQuery       AS NVARCHAR(MAX)  -- SQL文
    DECLARE @sqlSELECT      AS NVARCHAR(MAX)  -- SELECT句 
    DECLARE @sqlFROM        AS NVARCHAR(MAX)  -- FROM句 
    DECLARE @sqlJOIN        AS NVARCHAR(MAX)  -- JOIN句 
    DECLARE @sqlWHERE       AS NVARCHAR(MAX)  -- WHERE句 
    DECLARE @sqlParmDef     AS NVARCHAR(MAX)  -- SQLパラメータ定義
    DECLARE @intError       AS INT            -- ｴﾗｰｺｰﾄﾞ 
    DECLARE @createDateTimeWT AS VARCHAR(19)    --サブクエリの作成日時
    DECLARE @isUpdate         AS varchar(1)     --更新ﾌﾗｸﾞ

    --トランザクション
    BEGIN TRANSACTION

    /*------------------------------------------------------------------------*/
    /* 取得対象テーブルのロック                                               */
    /*------------------------------------------------------------------------*/

    -- サブクエリの作成日時を取得
    BEGIN
        SET @sqlQuery = ' SELECT @createDateTimeWT = MIN(SUB.作成日時)' + 
                        ' FROM (' + @subQuery + ') AS SUB'
                        
        SET @sqlParmDef = N' @createDateTimeWT varchar(19) OUTPUT, @subQuery NVARCHAR(max)'

        --SELECT @sqlQuery AS [SQL文],@sqlParmDef AS [SQLパラメータ定義]
        EXEC sp_executesql @sqlQuery, @sqlParmDef,@createDateTimeWT OUTPUT, @subQuery 

        SET @intError = @@error 
        IF @intError <> 0 GOTO Error_Proc
    END
    -- 仕入伝票の行ロック
    BEGIN
        SET @sqlQuery = ' SELECT @isUpdate = CASE WHEN ''' + @createDateTimeWT + ''' < MAX(仕入伝票.更新日付) THEN 1 ELSE 0 END' + 
                        ' FROM S_仕入伝票HF AS 仕入伝票 WITH (UPDLOCK, ROWLOCK)' + 
                        ' WHERE EXISTS ' +
                        '        (SELECT * FROM (' + @subQuery + ') AS SUB' +
                        '         WHERE SUB.企業CD = 仕入伝票.企業CD' + 
                        '           AND SUB.企業伝票番号 = 仕入伝票.企業伝票番号) ' 
                        
        SET @sqlParmDef = N' @isUpdate varchar(1) OUTPUT, @subQuery NVARCHAR(max)'

        --SELECT @sqlQuery AS [SQL文],@sqlParmDef AS [SQLパラメータ定義]
        EXEC sp_executesql @sqlQuery, @sqlParmDef,@isUpdate OUTPUT, @subQuery 

        SET @intError = @@error 
        IF @intError <> 0 GOTO Error_Proc

        --更新チェック
        IF @isUpdate = '1' GOTO Update_Error_Proc
    END

    /*------------------------------------------------------------------------*/
    /* S_電子帳簿データMF_納品明細書_企業を登録                               */
    /*------------------------------------------------------------------------*/
    BEGIN
        -- 初期化
        SET @sqlQuery = ''
        SET @sqlParmDef = ''
        
        SET @sqlQuery = ' INSERT INTO S_電子帳簿データMF_納品明細書_企業(' + 
                        ' 企業CD' + 
                        ' ,企業伝票番号' + 
                        ' ,行番号' + 
                        ' ,企業食材CD' + 
                        ' ,業者食材CD' + 
                        ' ,発注数量' + 
                        ' ,出荷数量' + 
                        ' ,仕入数量' + 
                        ' ,仕入単価' + 
                        ' ,店舗仕入単価' + 
                        ' ,仕入金額' + 
                        ' ,店舗仕入金額' + 
                        ' ,出荷明細備考' + 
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
                        ' ,MF.仕入数量' + 
                        ' ,MF.仕入単価' + 
                        ' ,MF.店舗仕入単価' + 
                        ' ,MF.仕入金額' + 
                        ' ,MF.店舗仕入金額' + 
                        ' ,S_伝票明細備考.明細備考' + 
                        ' ,MF.消費税区分' + 
                        ' ,MF.消費税率区分' + 
                        ' ,MF.税抜単価' + 
                        ' ,MF.店舗税抜単価' + 
                        ' ,MF.単価消費税' + 
                        ' ,MF.店舗単価消費税' + 
                        ' ,M_企業食材.企業食材名称 AS MST_企業食材名称' + 
                        ' ,M_業者企業食材.業者食材名称 AS MST_業者食材名称' + 
                        ' ,M_業者企業食材.規格 AS MST_規格' + 
                        ' ,M_業者企業食材.発注入数 AS MST_入数' + 
                        ' ,M_業者企業食材.発注単位 AS MST_発注単位' + 
                        ' ,M_業者企業食材.単価単位 AS MST_単価単位' + 
                        ' FROM (' + @subQuery + ') AS SUB ' +
                        ' LEFT JOIN [S_仕入伝票HF] AS HF WITH (NOLOCK)' +
                        '   ON SUB.企業CD = HF.企業CD' + 
                        '  AND SUB.企業伝票番号 = HF.企業伝票番号 ' + 
                        ' LEFT JOIN [S_仕入伝票MF] AS MF WITH (NOLOCK)' + 
                        ' ON MF.企業CD = HF.企業CD' + 
                        ' AND MF.企業伝票番号 = HF.企業伝票番号' + 
                        ' LEFT JOIN [S_伝票明細備考] WITH (NOLOCK)' + 
                        ' ON S_伝票明細備考.企業CD = MF.企業CD' + 
                        ' AND S_伝票明細備考.企業伝票番号 = MF.企業伝票番号' + 
                        ' AND S_伝票明細備考.行番号 = MF.行番号' + 
                        ' LEFT JOIN [M_企業食材] WITH (NOLOCK)' + 
                        ' ON M_企業食材.企業CD = MF.企業CD' + 
                        ' AND M_企業食材.企業食材CD = MF.企業食材CD' + 
                        ' LEFT LOOP JOIN [M_業者企業食材] WITH (NOLOCK)' + 
                        ' ON M_業者企業食材.企業CD = MF.企業CD' + 
                        ' AND M_業者企業食材.企業食材CD = MF.企業食材CD' + 
                        ' AND M_業者企業食材.業者CD = HF.仕入先CD' + 
                        ' AND M_業者企業食材.企業食材CD = MF.企業食材CD' + 
                        ' INNER JOIN [M_企業修正] WITH (NOLOCK)' + 
                        ' ON M_企業修正.企業CD = HF.企業CD' + 
                        ' WHERE' +  
                        ' M_企業修正.電子帳簿利用開始年月_納品明細書 <= HF.精算仕入日' +
                        ' AND NOT EXISTS (SELECT S_電子帳簿データ.*' +
                        ' FROM S_電子帳簿データHF_納品明細書_企業 AS S_電子帳簿データ' + 
                        ' WHERE S_電子帳簿データ.企業CD = SUB.企業CD' + 
                        ' AND S_電子帳簿データ.企業伝票番号 = SUB.企業伝票番号 ) '


        SET @intError = 0

        SET @sqlParmDef = N'@subQuery NVARCHAR(max)'

        --SELECT @sqlQuery AS [SQL文],@sqlParmDef AS [SQLパラメータ定義]
        EXEC sp_executesql @sqlQuery, @sqlParmDef, @subQuery
        SET @intError = @@error 
        IF @intError <> 0 GOTO Error_Proc

    END
    /*------------------------------------------------------------------------*/
    /* S_電子帳簿データHF_納品明細書_企業を登録                               */
    /*------------------------------------------------------------------------*/
    
    BEGIN
        -- 初期化
        SET @sqlQuery = ''
        SET @sqlParmDef = ''
        
        SET @sqlQuery = ' INSERT INTO S_電子帳簿データHF_納品明細書_企業(' + 
                        ' 企業CD ' + 
                        ' ,企業伝票番号 ' + 
                        ' ,伝票区分 ' + 
                        ' ,店舗CD ' + 
                        ' ,部門CD ' + 
                        ' ,仕入先CD ' + 
                        ' ,営業所CD ' + 
                        ' ,科目CD ' + 
                        ' ,発注日 ' + 
                        ' ,仕入日 ' + 
                        ' ,精算仕入日 ' + 
                        ' ,返品元年月 ' + 
                        ' ,旧税率ﾌﾗｸﾞ ' + 
                        ' ,消費税率 ' + 
                        ' ,消費税率_軽減 ' + 
                        ' ,店舗伝票合計金額 ' + 
                        ' ,店舗伝票外税対象金額 ' + 
                        ' ,店舗伝票外税対象金額_標準税率対象 ' + 
                        ' ,店舗伝票外税対象金額_軽減税率対象 ' + 
                        ' ,店舗伝票外税消費税金額 ' + 
                        ' ,店舗伝票外税消費税金額_標準税率対象 ' + 
                        ' ,店舗伝票外税消費税金額_軽減税率対象 ' + 
                        ' ,店舗伝票内税対象金額 ' + 
                        ' ,店舗伝票内税対象金額_標準税率対象 ' + 
                        ' ,店舗伝票内税対象金額_軽減税率対象 ' + 
                        ' ,店舗伝票内税消費税金額 ' + 
                        ' ,店舗伝票内税消費税金額_標準税率対象 ' + 
                        ' ,店舗伝票内税消費税金額_軽減税率対象 ' + 
                        ' ,店舗伝票非課税対象金額 ' + 
                        ' ,伝票合計金額 ' + 
                        ' ,伝票外税対象金額 ' + 
                        ' ,伝票外税対象金額_標準税率対象 ' + 
                        ' ,伝票外税対象金額_軽減税率対象 ' + 
                        ' ,伝票外税消費税金額 ' + 
                        ' ,伝票外税消費税金額_標準税率対象 ' + 
                        ' ,伝票外税消費税金額_軽減税率対象 ' + 
                        ' ,伝票内税対象金額 ' + 
                        ' ,伝票内税対象金額_標準税率対象 ' + 
                        ' ,伝票内税対象金額_軽減税率対象 ' + 
                        ' ,伝票内税消費税金額 ' + 
                        ' ,伝票内税消費税金額_標準税率対象 ' + 
                        ' ,伝票内税消費税金額_軽減税率対象 ' + 
                        ' ,伝票非課税対象金額 ' + 
                        ' ,伝票発行区分 ' + 
                        ' ,改訂番号 ' + 
                        ' ,ﾕｰｻﾞID ' + 
                        ' ,更新日付 ' + 
                        ' ,MST_企業名 ' + 
                        ' ,MST_店舗名 ' + 
                        ' ,MST_部門名 ' + 
                        ' ,MST_仕入先名 ' + 
                        ' ,MST_仕入先略称 ' + 
                        ' ,MST_営業所名 ' + 
                        ' ,MST_科目名 ' + 
                        ' ,MST_適格請求書発行事業者番号 ' + 
                        ' ,MST_消費税計算方法区分 ' + 
                        ' ,MST_消費税計算区分 ' + 
                        ' ,MST_適格請求書_確認メッセージ ' + 
                        ' ,MST_FCｵｰﾅｰ企業優先ﾌﾗｸﾞ ' + 
                        ' ,MST_FCｵｰﾅｰ企業CD ' + 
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
                        ' ,HF.発注日' +
                        ' ,HF.仕入日' +
                        ' ,HF.精算仕入日' +
                        ' ,HF.返品元年月' +
                        ' ,HF.旧税率ﾌﾗｸﾞ' +
                        ' ,ｻﾌﾞHF.消費税率' +
                        ' ,ｻﾌﾞHF.消費税率_軽減' +
                        ' ,HF.店舗伝票合計金額' +
                        ' ,HF.店舗伝票外税対象金額' +
                        ' ,HF.店舗伝票外税対象金額_標準税率対象' +
                        ' ,HF.店舗伝票外税対象金額_軽減税率対象' +
                        ' ,HF.店舗伝票外税消費税金額' +
                        ' ,HF.店舗伝票外税消費税金額_標準税率対象' +
                        ' ,HF.店舗伝票外税消費税金額_軽減税率対象' +
                        ' ,ｻﾌﾞHF.店舗伝票内税対象金額' +
                        ' ,ｻﾌﾞHF.店舗伝票内税対象金額_標準税率対象' +
                        ' ,ｻﾌﾞHF.店舗伝票内税対象金額_軽減税率対象' +
                        ' ,ｻﾌﾞHF.店舗伝票内税消費税金額' +
                        ' ,ｻﾌﾞHF.店舗伝票内税消費税金額_標準税率対象' +
                        ' ,ｻﾌﾞHF.店舗伝票内税消費税金額_軽減税率対象' +
                        ' ,ｻﾌﾞHF.店舗伝票非課税対象金額' +
                        ' ,HF.伝票合計金額' +
                        ' ,HF.伝票外税対象金額' +
                        ' ,HF.伝票外税対象金額_標準税率対象' +
                        ' ,HF.伝票外税対象金額_軽減税率対象' +
                        ' ,HF.伝票外税消費税金額' +
                        ' ,HF.伝票外税消費税金額_標準税率対象' +
                        ' ,HF.伝票外税消費税金額_軽減税率対象' +
                        ' ,ｻﾌﾞHF.伝票内税対象金額' +
                        ' ,ｻﾌﾞHF.伝票内税対象金額_標準税率対象' +
                        ' ,ｻﾌﾞHF.伝票内税対象金額_軽減税率対象' +
                        ' ,ｻﾌﾞHF.伝票内税消費税金額' +
                        ' ,ｻﾌﾞHF.伝票内税消費税金額_標準税率対象' +
                        ' ,ｻﾌﾞHF.伝票内税消費税金額_軽減税率対象' +
                        ' ,ｻﾌﾞHF.伝票非課税対象金額' +
                        ' ,HF.伝票発行区分' +
                        ' ,1 AS 改訂番号' +
                        ' ,''' + @userID + ''' AS ﾕｰｻﾞID' +
                        ' ,''' + @createDateTime + ''' AS 更新日付' + 
                        ' ,CASE WHEN DATALENGTH(ISNULL([M_取引設定].[企業表示名称], '''')) <> 0 ' + 
                        '       THEN M_取引設定.企業表示名称' + 
                        '       ELSE M_企業.企業名称' + 
                        '  END AS MST_企業名' + 
                        ' ,M_店舗.店舗名称 AS MST_店舗名' + 
                        ' ,M_部門.部門名称 AS MST_部門名称' + 
                        ' ,CASE WHEN DATALENGTH(ISNULL([M_取引設定].[自社表示名称], '''')) <> 0 ' + 
                        '       THEN M_取引設定.自社表示名称' + 
                        '       ELSE M_仕入先.仕入先名称' + 
                        '  END AS MST_仕入先名' + 
                        ' ,CASE WHEN DATALENGTH(ISNULL([M_取引設定].[自社表示名称], '''')) <> 0 ' + 
                        '       THEN M_取引設定.自社表示名称' + 
                        '       ELSE M_企業仕入先.仕入先略称' + 
                        '  END AS MST_仕入先略称' + 
                        ' ,M_仕入先営業所.営業所名称 AS MST_営業所名' + 
                        ' ,M_科目.科目名称 AS MST_科目名称' + 
                        ' ,CASE WHEN M_企業仕入先.消費税計算区分 = 1' + 
                        '   AND M_企業仕入先.適格請求書発行事業者登録番号出力区分 = 3' + 
                        '   AND M_FC管理.企業CD IS NULL AND M_FC管理.FCｵｰﾅｰ企業CD IS NULL' + 
                        '   AND M_FC管理2023.企業CD IS NULL AND M_FC管理2023.FCｵｰﾅｰ企業CD IS NULL' + 
                        '  THEN' +
                            --新事業者区分の場合
                        '   CASE WHEN HF.精算仕入日 >= M_企業仕入先.企業発行適格請求書_新事業者区分開始日 THEN' +
                        '     CASE WHEN M_企業仕入先.企業発行適格請求書_新事業者区分 = 1 THEN' +
                        '      CASE WHEN HF.精算仕入日 >= M_企業仕入先.企業発行適格請求書_事業者登録番号出力適用日' +
                        '       THEN M_企業仕入先.企業発行適格請求書_仕入先登録番号 ELSE '''' ' +
                        '      END' +
                        '     WHEN M_企業仕入先.企業発行適格請求書_新事業者区分 = 2 THEN '''' ' +
                        '     WHEN M_企業仕入先.企業発行適格請求書_新事業者区分 = 0 THEN' +
                        '      CASE' +
                                --新事業者区分の場合
                        '       WHEN HF.精算仕入日 >= M_仕入先.新事業者区分開始日 THEN' +
                        '        CASE WHEN M_仕入先.新事業者区分 = 1 AND HF.精算仕入日 >= M_仕入先.事業者登録番号出力適用日' +
                        '         THEN M_仕入先.適格請求書発行事業者登録番号 ELSE '''' ' +
                        '        END' +
                                --事業者区分の場合
                        '       ELSE' +
                        '        CASE WHEN M_仕入先.事業者区分 = 1 AND HF.精算仕入日 >= M_仕入先.事業者登録番号出力適用日' +
                        '         THEN M_仕入先.適格請求書発行事業者登録番号 ELSE '''' ' +
                        '        END' +
                        '       END' +
                        '     END' +
                             --事業者区分の場合
                        '   ELSE' +
                        '    CASE WHEN M_企業仕入先.企業発行適格請求書_事業者区分 = 1 THEN' +
                        '     CASE WHEN HF.精算仕入日 >= M_企業仕入先.企業発行適格請求書_事業者登録番号出力適用日' +
                        '      THEN M_企業仕入先.企業発行適格請求書_仕入先登録番号 ELSE '''' ' +
                        '     END' +
                        '    WHEN M_企業仕入先.企業発行適格請求書_事業者区分 = 2 THEN '''' ' +
                        '    WHEN M_企業仕入先.企業発行適格請求書_事業者区分 = 0 THEN' +
                              --新事業者区分の場合
                        '     CASE WHEN HF.精算仕入日 >= M_仕入先.新事業者区分開始日 THEN' +
                        '      CASE WHEN M_仕入先.新事業者区分 = 1 AND HF.精算仕入日 >= M_仕入先.事業者登録番号出力適用日' +
                        '       THEN M_仕入先.適格請求書発行事業者登録番号 ELSE '''' ' +
                        '      END' +
                              --事業者区分の場合
                        '     ELSE' +
                        '      CASE WHEN M_仕入先.事業者区分 = 1 AND HF.精算仕入日 >= M_仕入先.事業者登録番号出力適用日' +
                        '       THEN M_仕入先.適格請求書発行事業者登録番号 ELSE '''' ' +
                        '      END' +
                        '     END' +
                        '    END' +
                        '   END' +
                        '  ELSE '''' ' +
                        '  END AS MST_適格請求書発行事業者番号' +
                        ' ,M_企業仕入先.消費税計算方法区分 AS MST_消費税計算方法区分' + 
                        ' ,M_企業仕入先.消費税計算区分 AS MST_消費税計算区分' + 
                        ' ,M_企業仕入先.企業発行適格請求書_確認メッセージ AS MST_適格請求書_確認メッセージ' + 
                        ' ,M_取引設定.FCｵｰﾅｰ企業名称表示区分 AS MST_FCｵｰﾅｰ企業優先ﾌﾗｸﾞ' + 
                        ' ,M_店舗.FCｵｰﾅｰ企業CD AS MST_FCｵｰﾅｰ企業CD' + 
                        ' ,M_ｵｰﾅｰ企業.企業名称 AS MST_FCｵｰﾅｰ企業名' + 
                        ' FROM (' + @subQuery + ') AS SUB ' +
                        ' LEFT JOIN [S_仕入伝票HF] AS HF WITH (NOLOCK)' +
                        '   ON SUB.企業CD = HF.企業CD' + 
                        '  AND SUB.企業伝票番号 = HF.企業伝票番号 ' + 
                        ' LEFT JOIN [S_仕入伝票ｻﾌﾞHF] AS ｻﾌﾞHF WITH (NOLOCK)' + 
                        ' ON ｻﾌﾞHF.企業CD = HF.企業CD' + 
                        ' AND ｻﾌﾞHF.企業伝票番号 = HF.企業伝票番号' + 
                        ' LEFT JOIN [M_取引設定] WITH (NOLOCK)' + 
                        ' ON M_取引設定.企業CD = HF.企業CD' + 
                        ' AND M_取引設定.仕入先CD = HF.仕入先CD' + 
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
                        ' INNER JOIN [M_企業仕入先] WITH (NOLOCK)' + 
                        ' ON M_企業仕入先.企業CD = HF.企業CD' + 
                        ' AND M_企業仕入先.仕入先CD = HF.仕入先CD' + 
                        ' LEFT JOIN [M_仕入先営業所] WITH (NOLOCK)' + 
                        ' ON M_仕入先営業所.仕入先CD = HF.仕入先CD' + 
                        ' AND M_仕入先営業所.営業所CD = HF.仕入先営業所CD' + 
                        ' INNER JOIN [M_科目] WITH (NOLOCK)' + 
                        ' ON M_科目.企業CD = HF.企業CD' + 
                        ' AND M_科目.科目CD = HF.科目CD' + 
                        ' INNER JOIN [M_企業修正] WITH (NOLOCK)' + 
                        ' ON M_企業修正.企業CD = HF.企業CD' + 
                        ' LEFT JOIN [M_FC管理] WITH (NOLOCK)' + 
                        ' ON HF.企業CD = M_FC管理.FCｵｰﾅｰ企業CD' + 
                        ' LEFT JOIN [M_FC管理2023] WITH (NOLOCK)' + 
                        ' ON HF.企業CD = M_FC管理2023.FCｵｰﾅｰ企業CD' + 
                        ' LEFT JOIN [M_企業] AS M_ｵｰﾅｰ企業 WITH (NOLOCK)' + 
                        ' ON M_店舗.FCｵｰﾅｰ企業CD = M_ｵｰﾅｰ企業.企業CD' + 
                        ' WHERE' +  
                        ' M_企業修正.電子帳簿利用開始年月_納品明細書 <= HF.精算仕入日' +
                        ' AND NOT EXISTS (SELECT S_電子帳簿データ.*' +
                        ' FROM S_電子帳簿データHF_納品明細書_企業 AS S_電子帳簿データ' + 
                        ' WHERE S_電子帳簿データ.企業CD = SUB.企業CD' + 
                        ' AND S_電子帳簿データ.企業伝票番号 = SUB.企業伝票番号 )'

        SET @intError = 0

        SET @sqlParmDef = N'@userID varchar(8)'
        SET @sqlParmDef = @sqlParmDef + N',@createDateTime varchar(19)'
        SET @sqlParmDef = @sqlParmDef + N',@subQuery NVARCHAR(max)'

        --SELECT @sqlQuery AS [SQL文],@sqlParmDef AS [SQLパラメータ定義]
        EXEC sp_executesql @sqlQuery, @sqlParmDef, @userID, @createDateTime, @subQuery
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


