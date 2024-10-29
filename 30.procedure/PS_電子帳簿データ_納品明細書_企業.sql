IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[PS_電子帳簿データ_納品明細書_企業]') AND OBJECTPROPERTY(id, N'IsProcedure') = 1)
    DROP PROCEDURE [dbo].[PS_電子帳簿データ_納品明細書_企業]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[PS_電子帳簿データ_納品明細書_企業]
    @createDateTime      varchar(26)     /* 作成日時 */
    ,@sessionID          nvarchar(60)    /* SessionID */
    ,@kigyoCd            int             /* 企業CD */
    ,@programID          bit             /* 呼び出し元プログラムIDの判定（0：TSR140、1：TKP110） */
    ,@targetTable        varchar(26)     /* 取得対象テーブル（SVS_納品明細書(k、4伝票k)） */
    ,@selectFlg          bit             /* 選択ﾌﾗｸﾞ（0:プレビュー押下による発行、1:選択発行） */
    ,@fromYMD            varchar(26)     /* 月度開始日 */
    ,@toYMD              varchar(26)     /* 月度終了日 */
AS
/************************************************************************
 *  オブジェクト: [PS_電子帳簿データ_納品明細書_企業]
 *  機能概要    : S_電子帳簿データHF_納品明細書_企業・S_電子帳簿データMF_納品明細書_企業の作成
 *  引数        : @createDateTime : 作成日時
 *              : @sessionID      : SessionID
 *              : @kigyoCd        : 企業CD
 *              : @programID      : 呼び出し元プログラムIDの判定（0：TSR140、1：TKP110）
 *              : @targetTable    : 取得対象テーブル（SVS_納品明細書(k、4伝票k)）
 *              : @selectFlg      : 選択ﾌﾗｸﾞ（0:プレビュー押下による発行、1:選択発行）
 *              : @fromYMD        : 月度開始日
 *              : @toYMD          : 月度終了日
 *  戻り値      : （戻り値の説明）
 *  備考        : （何かあれば）
 *  更新履歴    : Rev 24.10.28  V2A9-868 納品明細書の改正電子帳簿保存法対応（s-1257） by 山下
 ************************************************************************/
BEGIN
    DECLARE @sqlQuery    AS NVARCHAR(MAX)  -- SQL文
    DECLARE @sqlSELECT   AS NVARCHAR(MAX)  -- SELECT句 
    DECLARE @sqlFROM     AS NVARCHAR(MAX)  -- FROM句 
    DECLARE @sqlJOIN     AS NVARCHAR(MAX)  -- JOIN句 
    DECLARE @sqlWHERE    AS NVARCHAR(MAX)  -- WHERE句 
    DECLARE @vcrTableNm  AS VARCHAR(11)    -- 共通ﾃｰﾌﾞﾙ名 
    DECLARE @sqlParmDef  AS NVARCHAR(MAX)  -- SQLパラメータ定義
    DECLARE @intError    AS INT            -- ｴﾗｰｺｰﾄﾞ 
    
    /* S_電子帳簿データHF_納品明細書_企業用一時テーブル作成 */
    CREATE TABLE #HFTbl(
        企業CD                           numeric(8,0)
        ,企業伝票番号                    numeric(8,0)
        ,伝票区分                        numeric(1,0)
        ,店舗CD                          numeric(4,0)
        ,部門CD                          numeric(4,0)
        ,仕入先CD                        numeric(8,0)
        ,営業所CD                        numeric(3,0)
        ,科目CD                          numeric(4,0)
        ,発注日                          varchar(10)
        ,仕入日                          varchar(10)
        ,精算仕入日                      varchar(10)
        ,返品元年月                      varchar(7)
        ,消費税率                        money(19,4)
        ,消費税率_軽減                   money(19,4)
        ,店舗伝票合計金額                numeric(8,0)
        ,店舗伝票外税対象金額            numeric(8,0)
        ,店舗伝票外税消費税金額          numeric(8,0)
        ,伝票合計金額                    numeric(8,0)
        ,伝票外税対象金額                numeric(8,0)
        ,伝票外税消費税金額              numeric(8,0)
        ,改訂番号                        numeric(4,0)
        ,ﾕｰｻﾞID                          varchar(8)
        ,更新日付                        varchar(19)
        ,MST_企業名                      varchar(50)
        ,MST_店舗名                      varchar(50)
        ,MST_部門名称                    varchar(50)
        ,MST_仕入先名                    varchar(50)
        ,MST_仕入先略称                  varchar(50)
        ,MST_営業所名                    varchar(50)
        ,MST_科目名称                    varchar(50)
        ,MST_適格請求書発行事業者番号    varchar(14)
        ,MST_消費税計算方法区分          numeric(1,0)
        ,MST_消費税計算区分              numeric(1,0)
        ,MST_適格請求書_確認メッセージ   varchar(100)
        ,MST_FCｵｰﾅｰ企業優先ﾌﾗｸﾞ          numeric(1,0)
        ,MST_FCｵｰﾅｰ企業CD                numeric(8,0)
        ,MST_FCｵｰﾅｰ企業名                varchar(50)
    )
    
    /*------------------------------------------------------------------------*/
    /* 共通部分SQL文作成                                */
    /*------------------------------------------------------------------------*/

    SET @vcrTableNm = 'S_仕入伝票HF'

    /*------------------------------------------------------------------------*/
    /* FROM句                                                                   */
    /*------------------------------------------------------------------------*/

    SET @sqlFROM = 'from ' + @vcrTableNm              

    /*------------------------------------------------------------------------*/
    /* JOIN句                                                                   */
    /*------------------------------------------------------------------------*/
    IF @programID = 0 
    BEGIN
        /* TSR140から呼び出しの場合は、@targetTableに存在するレコードを取得する */
        SET @sqlJOIN = 'inner join ' + @targetTable + 
                       'on' + @targetTable + '.企業CD = ' + @vcrTableNm + '.企業CD' + 
                       'on' + @targetTable + '.企業伝票番号 = ' + @vcrTableNm + '.企業伝票番号'  
    END

    /*------------------------------------------------------------------------*/
    /* WHERE句                                                                   */
    /*------------------------------------------------------------------------*/
    IF @programID = 0 
    BEGIN
        SET @sqlWHERE = ' where ' + @targetTable + '.SESSIONID = ' + @SESSIONID + 
                        ' and '+ @targetTable + '.作成日時 = ' + @CreateDateTime + 
                        ' and '+ @targetTable + '.行番号 = 1 ' 
        IF @selectFlg = 1
        BEGIN
            SET @sqlWHERE = @sqlWHERE + ' and ' + @targetTable + '.選択ﾌﾗｸﾞ = 1 ' 
        END
    END
    ELSE
    BEGIN
        SET @sqlWHERE = ' where ' + @vcrTableNm + '.精算仕入日 between ' + @fromYMD + 'and' + @toYMD + 
                        ' and ' + @vcrTableNm + '.企業CD = ' + @kigyoCD 
    END

        /*------------------------------------------------------------------------*/
    /*         　　　一時ﾃｰﾌﾞﾙへ情報を登録           */
    /*------------------------------------------------------------------------*/
    BEGIN
    SET @sqlQuery = 'INSERT INTO #HFTbl( ' +
                    '企業CD ,企業伝票番号 ,伝票区分 ,店舗CD ,部門CD ,仕入先CD ,営業所CD ,科目CD ' + 
                    ',発注日 ,仕入日 ,精算仕入日 ,返品元年月 ,消費税率 ,消費税率_軽減, ' + 
                    ',店舗伝票合計金額 ,店舗伝票外税対象金額 ,店舗伝票外税消費税金額 ,伝票合計金額 ,伝票外税対象金額 ,伝票外税消費税金額 ' + 
                    ',改訂番号 ,ﾕｰｻﾞID ,更新日付 ' + 
                    ',MST_企業名 ,MST_店舗名 ,MST_部門名称 ,MST_仕入先名 ,MST_仕入先略称 ,MST_営業所名 ,MST_科目名称' + 
                    ',MST_適格請求書発行事業者番号 ,MST_消費税計算方法区分 ,MST_消費税計算区分 ,MST_適格請求書_確認メッセージ ' + 
                    ',MST_FCｵｰﾅｰ企業優先ﾌﾗｸﾞ ,MST_FCｵｰﾅｰ企業CD ,MST_FCｵｰﾅｰ企業名 ' 
     
    SET @sqlQuery = @sqlQuery + 'SELECT ' + 
    -- 詳細設計書見てかく
                    ' HF.企業CD ,HF.企業伝票番号 ,HF.伝票区分 ,HF.店舗CD ,HF.部門CD ,HF.仕入先CD ,HF.営業所CD ,HF.科目CD ' + 
                    ',HF.発注日 ,HF.仕入日 ,HF.精算仕入日 ,HF.返品元年月 ,HF.消費税率 ,HF.消費税率_軽減 ' + 
                    ',HF.店舗伝票合計金額 ,HF.店舗伝票外税対象金額 ,HF.店舗伝票外税消費税金額 ,HF.伝票合計金額 ,HF.伝票外税対象金額 ,HF.伝票外税消費税金額 ' + 
                    ',1 ,HF.ﾕｰｻﾞID ,' + @CreateDateTime + 
                    ',HF.MST_企業名 ,HF.MST_店舗名 ,HF.MST_部門名称 ,HF.MST_仕入先名 ,HF.MST_仕入先略称 ,HF.MST_営業所名 ,HF.MST_科目名称 ' + 
                    ',HF.MST_適格請求書発行事業者番号 ,HF.MST_消費税計算方法区分 ,HF.MST_消費税計算区分 ,HF.MST_適格請求書_確認メッセージ ' + 
                    ',HF.MST_FCｵｰﾅｰ企業優先ﾌﾗｸﾞ ,HF.MST_FCｵｰﾅｰ企業CD ,HF.MST_FCｵｰﾅｰ企業名 ' 
    
    SET @sqlParmDef = N'@CreateDateTime varchar(26)'

    SET @sqlQuery = @sqlQuery + @sqlFROM + @sqlJOIN + @sqlWHERE 
    SET @intError = 0
    --SELECT @sqlQuery AS [SQL文],@sqlParmDef AS [SQLパラメータ定義]
    EXEC sp_executesql @sqlQuery, @sqlParmDef, CreateDateTime
    SET @intError = @@error 
    IF @intError <> 0 RETURN 999 --未確定数値
    
    END
    
    RETURN 0
END

GO
