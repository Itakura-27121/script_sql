IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[PM_WM_配送締時間設定_仕入先作成]') AND OBJECTPROPERTY(id, N'IsProcedure') = 1)
    DROP PROCEDURE [dbo].[PM_WM_配送締時間設定_仕入先作成]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[PM_WM_配送締時間設定_仕入先作成]
     @varCreateDateTime varchar(26)
    ,@varAspitID        nvarchar(60)
    ,@numShiiresakiCode numeric(8, 0)
    ,@varKigyoCodes varchar(MAX)
    ,@varEigyoshoCodes varchar(MAX)
    ,@varTenpoCodes varchar(MAX)
    ,@numHaisouPatternCode numeric(5, 0) = 99999
AS
/************************************************************************
 *  オブジェクト: [PM_WM_配送締時間設定_仕入先作成]
 *  機能概要    : [WM_配送締時間設定_仕入先]に配送データを登録する
 *  引数        : @varCreateDateTime    : 作成日時
 *              : @varAspitID           : AspitID
 *              : @numShiiresakiCode    : 仕入先CD
 *              : @varKigyoCodes        : 企業CD（カンマ区切り複数指定可。未指定時は空文字を渡すこと）
 *              : @varEigyoshoCodes     : 営業所CD（カンマ区切り複数指定可。未指定時は空文字を渡すこと）
 *              : @varTenpoCodes        : 店舗CD（カンマ区切り複数指定可。未指定時は空文字を渡すこと）
 *              : @numHaisouPatternCode : 配送ﾊﾟﾀｰﾝCD（省略可）
 *  備考        : 作成したワークは利用が終わったら各機能側にて削除すること
 *  更新履歴    : Rev 23.4.19  V2A9-339 配送締時間設定（臨時）へのアラート機能追加(s-1150) 新規作成 by 松尾
 *              : Rev 24.7.4   V2A9-516 配送締め時間設定の簡素化について（s-1231） by 川村
 ************************************************************************/
BEGIN

    --事前削除
    DELETE FROM [WM_配送締時間設定_仕入先]
     WHERE [作成日時] = @varCreateDateTime
       AND [AspitID]  = @varAspitID

    /***************************************************
    ■UPDATEをかけていくためのベースを登録■
    ***************************************************/

    DECLARE @varSql varchar(MAX) = ''
    SET @varSql = @varSql + ' INSERT INTO [WM_配送締時間設定_仕入先]'
    SET @varSql = @varSql + '      ( [作成日時]'
    SET @varSql = @varSql + '       ,[AspitID]'
    SET @varSql = @varSql + '       ,[仕入先CD]'
    SET @varSql = @varSql + '       ,[企業CD]'
    SET @varSql = @varSql + '       ,[営業所CD]'
    SET @varSql = @varSql + '       ,[店舗CD]'
    SET @varSql = @varSql + '       ,[配送ﾊﾟﾀｰﾝCD]'
    SET @varSql = @varSql + '       ,[納品日]'
    SET @varSql = @varSql + '       ,[納品曜日]'
    SET @varSql = @varSql + '       ,[発注日]'
    SET @varSql = @varSql + '       ,[発注曜日]'
    SET @varSql = @varSql + '       ,[リードタイム]'
    SET @varSql = @varSql + '       ,[発注締時間]'
    SET @varSql = @varSql + '       ,[設定存在フラグ]'
    SET @varSql = @varSql + '      )'
    SET @varSql = @varSql + ' SELECT DISTINCT ''' + @varCreateDateTime + ''' AS 作成日時'
    SET @varSql = @varSql + '                ,''' + @varAspitID + ''' AS AspitID'
    SET @varSql = @varSql + '                ,[M_企業仕入先].[仕入先CD]'
    SET @varSql = @varSql + '                ,[M_企業仕入先].[企業CD]'
    SET @varSql = @varSql + '                ,ISNULL([M_仕入先営業所設定].[営業所CD], 0) AS 営業所CD'
    SET @varSql = @varSql + '                ,[M_店舗].[店舗CD]'
    SET @varSql = @varSql + '                ,WK_配送ﾊﾟﾀｰﾝ.[配送ﾊﾟﾀｰﾝCD]'
    SET @varSql = @varSql + '                ,WK_納品日.[納品日]'
    SET @varSql = @varSql + '                ,CASE WHEN WK_納品日.[納品日] = ''9999/99/99'''
    SET @varSql = @varSql + '                      THEN WK_曜日.曜日CD'
    SET @varSql = @varSql + '                      ELSE DATEPART(WEEKDAY, CONVERT(DATE, WK_納品日.[納品日]))'
    SET @varSql = @varSql + '                 END AS 納品曜日'
    SET @varSql = @varSql + '                ,'''' AS 発注日'
    SET @varSql = @varSql + '                ,0 AS 発注曜日'
    SET @varSql = @varSql + '                ,0 AS リードタイム'
    SET @varSql = @varSql + '                ,'''' AS 発注締時間'
    SET @varSql = @varSql + '                ,0 AS 設定存在フラグ'
    SET @varSql = @varSql + '   FROM [M_企業仕入先] WITH(NOLOCK)'
    SET @varSql = @varSql + '  INNER JOIN [M_店舗] WITH(NOLOCK)'
    SET @varSql = @varSql + '     ON [M_店舗].[企業CD] = [M_企業仕入先].[企業CD]'
    SET @varSql = @varSql + '   LEFT JOIN [M_仕入先営業所設定] WITH(NOLOCK)'
    SET @varSql = @varSql + '     ON [M_仕入先営業所設定].[仕入先CD] = [M_企業仕入先].[仕入先CD]'
    SET @varSql = @varSql + '    AND [M_仕入先営業所設定].[企業CD]   = [M_企業仕入先].[企業CD]'
    SET @varSql = @varSql + '    AND [M_仕入先営業所設定].[店舗CD]   = [M_店舗].[店舗CD]'
    SET @varSql = @varSql + '  INNER JOIN (SELECT [企業CD]'
    SET @varSql = @varSql + '                    ,[仕入先CD]'
    SET @varSql = @varSql + '                    ,[配送ﾊﾟﾀｰﾝCD]'
    SET @varSql = @varSql + '                FROM [M_仕入先配送ﾊﾟﾀｰﾝ] WITH(NOLOCK)'
    SET @varSql = @varSql + '               UNION ALL'
    SET @varSql = @varSql + '              SELECT 0 AS 企業CD'
    SET @varSql = @varSql + '                    ,0 AS 仕入先CD'
    SET @varSql = @varSql + '                    ,0 AS 配送ﾊﾟﾀｰﾝCD'
    SET @varSql = @varSql + '             ) AS WK_配送ﾊﾟﾀｰﾝ'
    SET @varSql = @varSql + '     ON (    [WK_配送ﾊﾟﾀｰﾝ].[企業CD] = [M_企業仕入先].[企業CD]'
    SET @varSql = @varSql + '         AND ([WK_配送ﾊﾟﾀｰﾝ].[仕入先CD] = [M_企業仕入先].[仕入先CD])'
    SET @varSql = @varSql + '        )'
    SET @varSql = @varSql + '     OR (    [WK_配送ﾊﾟﾀｰﾝ].[企業CD] = 0'
    SET @varSql = @varSql + '         AND ([WK_配送ﾊﾟﾀｰﾝ].[仕入先CD] = 0)'
    SET @varSql = @varSql + '        )'
    SET @varSql = @varSql + '  INNER JOIN (SELECT DISTINCT [仕入先CD]'
    SET @varSql = @varSql + '                             ,[納品日]'
    SET @varSql = @varSql + '                FROM [M_仕入先ｶﾚﾝﾀﾞ] WITH(NOLOCK)'
    SET @varSql = @varSql + '               WHERE [休日区分] = 1'
    SET @varSql = @varSql + '                 AND [発注日]   >= CASE WHEN FORMAT(GETDATE(), ''HH:mm:ss'') BETWEEN ''00:00:00'' AND ''04:00:00'''
    SET @varSql = @varSql + '                                        THEN FORMAT(DATEADD(DAY, -1, GETDATE()), ''yyyy/MM/dd'')'
    SET @varSql = @varSql + '                                        ELSE FORMAT(GETDATE(), ''yyyy/MM/dd'')'
    SET @varSql = @varSql + '                                   END'
    SET @varSql = @varSql + '               UNION ALL'
    SET @varSql = @varSql + '              SELECT 0 AS 仕入先CD'
    SET @varSql = @varSql + '                    ,''9999/99/99'' AS 納品日'
    SET @varSql = @varSql + '             ) AS WK_納品日'
    SET @varSql = @varSql + '     ON WK_納品日.[仕入先CD] = [M_企業仕入先].[仕入先CD]'
    SET @varSql = @varSql + '     OR WK_納品日.[仕入先CD] = 0'
    SET @varSql = @varSql + '  CROSS JOIN (SELECT 1 AS 曜日CD UNION ALL SELECT 2 AS 曜日CD UNION ALL SELECT 3 AS 曜日CD UNION ALL'
    SET @varSql = @varSql + '              SELECT 4 AS 曜日CD UNION ALL SELECT 5 AS 曜日CD UNION ALL SELECT 6 AS 曜日CD UNION ALL SELECT 7 AS 曜日CD'
    SET @varSql = @varSql + '             ) AS WK_曜日'
    SET @varSql = @varSql + '  WHERE [M_企業仕入先].[仕入先CD]       = ' + CONVERT(varchar(8), @numShiiresakiCode)

    IF @varKigyoCodes <> ''
        SET @varSql = @varSql + ' AND [M_企業仕入先].[企業CD] IN (' + @varKigyoCodes + ')'

    IF @varEigyoshoCodes <> ''
        SET @varSql = @varSql + ' AND ISNULL([M_仕入先営業所設定].[営業所CD], 0) IN (' + @varEigyoshoCodes + ')'

    IF @varTenpoCodes <> ''
        SET @varSql = @varSql + ' AND [M_店舗].[店舗CD] IN (' + @varTenpoCodes + ')'

    IF @numHaisouPatternCode <> 99999
        SET @varSql = @varSql + ' AND WK_配送ﾊﾟﾀｰﾝ.[配送ﾊﾟﾀｰﾝCD] = ' + CONVERT(varchar(5), @numHaisouPatternCode)

    EXECUTE(@varSql)

    /***************************************************
    ■基本設定の反映（配送設定）■
    ***************************************************/

    --企業設定
    UPDATE [WM_配送締時間設定_仕入先]
       SET [設定存在フラグ] = CASE WHEN CASE [WM_配送締時間設定_仕入先].[納品曜日] WHEN 1 THEN WK_配送基本.[納品日1]
                                                                                   WHEN 2 THEN WK_配送基本.[納品日2]
                                                                                   WHEN 3 THEN WK_配送基本.[納品日3]
                                                                                   WHEN 4 THEN WK_配送基本.[納品日4]
                                                                                   WHEN 5 THEN WK_配送基本.[納品日5]
                                                                                   WHEN 6 THEN WK_配送基本.[納品日6]
                                                                                   WHEN 7 THEN WK_配送基本.[納品日7] END > -1
                                   THEN 1 ELSE 0 END
          ,[発注日]         = '9999/99/99'
          ,[発注曜日]       = CASE [納品曜日] WHEN 1 THEN WK_配送基本.[発注曜日1]
                                              WHEN 2 THEN WK_配送基本.[発注曜日2]
                                              WHEN 3 THEN WK_配送基本.[発注曜日3]
                                              WHEN 4 THEN WK_配送基本.[発注曜日4]
                                              WHEN 5 THEN WK_配送基本.[発注曜日5]
                                              WHEN 6 THEN WK_配送基本.[発注曜日6]
                                              WHEN 7 THEN WK_配送基本.[発注曜日7] END
          ,[リードタイム]   = CASE [納品曜日] WHEN 1 THEN WK_配送基本.[納品日1]
                                              WHEN 2 THEN WK_配送基本.[納品日2]
                                              WHEN 3 THEN WK_配送基本.[納品日3]
                                              WHEN 4 THEN WK_配送基本.[納品日4]
                                              WHEN 5 THEN WK_配送基本.[納品日5]
                                              WHEN 6 THEN WK_配送基本.[納品日6]
                                              WHEN 7 THEN WK_配送基本.[納品日7] END
      FROM [WM_配送締時間設定_仕入先]
     INNER JOIN (SELECT [企業CD]
                       ,[仕入先CD]
                       ,[営業所CD]
                       ,[店舗CD]
                       ,[配送ﾊﾟﾀｰﾝCD]
                       ,[納品日1]
                       ,[納品日2]
                       ,[納品日3]
                       ,[納品日4]
                       ,[納品日5]
                       ,[納品日6]
                       ,[納品日7]
                       ,CASE WHEN ((1 + 7) - [納品日1] % 7) % 7 = 0 THEN 7 ELSE ((1 + 7) - [納品日1] % 7) % 7 END AS 発注曜日1
                       ,CASE WHEN ((2 + 7) - [納品日2] % 7) % 7 = 0 THEN 7 ELSE ((2 + 7) - [納品日2] % 7) % 7 END AS 発注曜日2
                       ,CASE WHEN ((3 + 7) - [納品日3] % 7) % 7 = 0 THEN 7 ELSE ((3 + 7) - [納品日3] % 7) % 7 END AS 発注曜日3
                       ,CASE WHEN ((4 + 7) - [納品日4] % 7) % 7 = 0 THEN 7 ELSE ((4 + 7) - [納品日4] % 7) % 7 END AS 発注曜日4
                       ,CASE WHEN ((5 + 7) - [納品日5] % 7) % 7 = 0 THEN 7 ELSE ((5 + 7) - [納品日5] % 7) % 7 END AS 発注曜日5
                       ,CASE WHEN ((6 + 7) - [納品日6] % 7) % 7 = 0 THEN 7 ELSE ((6 + 7) - [納品日6] % 7) % 7 END AS 発注曜日6
                       ,CASE WHEN ((7 + 7) - [納品日7] % 7) % 7 = 0 THEN 7 ELSE ((7 + 7) - [納品日7] % 7) % 7 END AS 発注曜日7
                   FROM [M_配送基本2014] WITH(NOLOCK)
                  WHERE [営業所CD] = 0
                    AND [店舗CD]   = 0
                ) AS WK_配送基本
        ON WK_配送基本.[企業CD]      = [WM_配送締時間設定_仕入先].[企業CD]
       AND WK_配送基本.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
       AND WK_配送基本.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
     WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
       AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
       AND [WM_配送締時間設定_仕入先].[納品日] = '9999/99/99'

    --営業所設定
    UPDATE [WM_配送締時間設定_仕入先]
       SET [設定存在フラグ] = CASE WHEN CASE [WM_配送締時間設定_仕入先].[納品曜日] WHEN 1 THEN WK_配送基本.[納品日1]
                                                                                   WHEN 2 THEN WK_配送基本.[納品日2]
                                                                                   WHEN 3 THEN WK_配送基本.[納品日3]
                                                                                   WHEN 4 THEN WK_配送基本.[納品日4]
                                                                                   WHEN 5 THEN WK_配送基本.[納品日5]
                                                                                   WHEN 6 THEN WK_配送基本.[納品日6]
                                                                                   WHEN 7 THEN WK_配送基本.[納品日7] END > -1
                                   THEN 1 ELSE 0 END
          ,[発注日]         = '9999/99/99'
          ,[発注曜日]       = CASE [納品曜日] WHEN 1 THEN WK_配送基本.[発注曜日1]
                                              WHEN 2 THEN WK_配送基本.[発注曜日2]
                                              WHEN 3 THEN WK_配送基本.[発注曜日3]
                                              WHEN 4 THEN WK_配送基本.[発注曜日4]
                                              WHEN 5 THEN WK_配送基本.[発注曜日5]
                                              WHEN 6 THEN WK_配送基本.[発注曜日6]
                                              WHEN 7 THEN WK_配送基本.[発注曜日7] END
          ,[リードタイム]   = CASE [納品曜日] WHEN 1 THEN WK_配送基本.[納品日1]
                                              WHEN 2 THEN WK_配送基本.[納品日2]
                                              WHEN 3 THEN WK_配送基本.[納品日3]
                                              WHEN 4 THEN WK_配送基本.[納品日4]
                                              WHEN 5 THEN WK_配送基本.[納品日5]
                                              WHEN 6 THEN WK_配送基本.[納品日6]
                                              WHEN 7 THEN WK_配送基本.[納品日7] END
      FROM [WM_配送締時間設定_仕入先]
     INNER JOIN (SELECT [企業CD]
                       ,[仕入先CD]
                       ,[営業所CD]
                       ,[店舗CD]
                       ,[配送ﾊﾟﾀｰﾝCD]
                       ,[納品日1]
                       ,[納品日2]
                       ,[納品日3]
                       ,[納品日4]
                       ,[納品日5]
                       ,[納品日6]
                       ,[納品日7]
                       ,CASE WHEN ((1 + 7) - [納品日1] % 7) % 7 = 0 THEN 7 ELSE ((1 + 7) - [納品日1] % 7) % 7 END AS 発注曜日1
                       ,CASE WHEN ((2 + 7) - [納品日2] % 7) % 7 = 0 THEN 7 ELSE ((2 + 7) - [納品日2] % 7) % 7 END AS 発注曜日2
                       ,CASE WHEN ((3 + 7) - [納品日3] % 7) % 7 = 0 THEN 7 ELSE ((3 + 7) - [納品日3] % 7) % 7 END AS 発注曜日3
                       ,CASE WHEN ((4 + 7) - [納品日4] % 7) % 7 = 0 THEN 7 ELSE ((4 + 7) - [納品日4] % 7) % 7 END AS 発注曜日4
                       ,CASE WHEN ((5 + 7) - [納品日5] % 7) % 7 = 0 THEN 7 ELSE ((5 + 7) - [納品日5] % 7) % 7 END AS 発注曜日5
                       ,CASE WHEN ((6 + 7) - [納品日6] % 7) % 7 = 0 THEN 7 ELSE ((6 + 7) - [納品日6] % 7) % 7 END AS 発注曜日6
                       ,CASE WHEN ((7 + 7) - [納品日7] % 7) % 7 = 0 THEN 7 ELSE ((7 + 7) - [納品日7] % 7) % 7 END AS 発注曜日7
                   FROM [M_配送基本2014] WITH(NOLOCK)
                  WHERE [営業所CD] > 0
                    AND [店舗CD]   = 0
                ) AS WK_配送基本
        ON WK_配送基本.[企業CD]      = [WM_配送締時間設定_仕入先].[企業CD]
       AND WK_配送基本.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
       AND WK_配送基本.[営業所CD]    = [WM_配送締時間設定_仕入先].[営業所CD]
       AND WK_配送基本.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
     WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
       AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
       AND [WM_配送締時間設定_仕入先].[納品日] = '9999/99/99'

    --店舗設定
    UPDATE [WM_配送締時間設定_仕入先]
       SET [設定存在フラグ] = CASE WHEN CASE [WM_配送締時間設定_仕入先].[納品曜日] WHEN 1 THEN WK_配送基本.[納品日1]
                                                                                   WHEN 2 THEN WK_配送基本.[納品日2]
                                                                                   WHEN 3 THEN WK_配送基本.[納品日3]
                                                                                   WHEN 4 THEN WK_配送基本.[納品日4]
                                                                                   WHEN 5 THEN WK_配送基本.[納品日5]
                                                                                   WHEN 6 THEN WK_配送基本.[納品日6]
                                                                                   WHEN 7 THEN WK_配送基本.[納品日7] END > -1
                                   THEN 1 ELSE 0 END
          ,[発注日]         = '9999/99/99'
          ,[発注曜日]       = CASE [納品曜日] WHEN 1 THEN WK_配送基本.[発注曜日1]
                                              WHEN 2 THEN WK_配送基本.[発注曜日2]
                                              WHEN 3 THEN WK_配送基本.[発注曜日3]
                                              WHEN 4 THEN WK_配送基本.[発注曜日4]
                                              WHEN 5 THEN WK_配送基本.[発注曜日5]
                                              WHEN 6 THEN WK_配送基本.[発注曜日6]
                                              WHEN 7 THEN WK_配送基本.[発注曜日7] END
          ,[リードタイム]   = CASE [納品曜日] WHEN 1 THEN WK_配送基本.[納品日1]
                                              WHEN 2 THEN WK_配送基本.[納品日2]
                                              WHEN 3 THEN WK_配送基本.[納品日3]
                                              WHEN 4 THEN WK_配送基本.[納品日4]
                                              WHEN 5 THEN WK_配送基本.[納品日5]
                                              WHEN 6 THEN WK_配送基本.[納品日6]
                                              WHEN 7 THEN WK_配送基本.[納品日7] END
      FROM [WM_配送締時間設定_仕入先]
     INNER JOIN (SELECT [企業CD]
                       ,[仕入先CD]
                       ,[営業所CD]
                       ,[店舗CD]
                       ,[配送ﾊﾟﾀｰﾝCD]
                       ,[納品日1]
                       ,[納品日2]
                       ,[納品日3]
                       ,[納品日4]
                       ,[納品日5]
                       ,[納品日6]
                       ,[納品日7]
                       ,CASE WHEN ((1 + 7) - [納品日1] % 7) % 7 = 0 THEN 7 ELSE ((1 + 7) - [納品日1] % 7) % 7 END AS 発注曜日1
                       ,CASE WHEN ((2 + 7) - [納品日2] % 7) % 7 = 0 THEN 7 ELSE ((2 + 7) - [納品日2] % 7) % 7 END AS 発注曜日2
                       ,CASE WHEN ((3 + 7) - [納品日3] % 7) % 7 = 0 THEN 7 ELSE ((3 + 7) - [納品日3] % 7) % 7 END AS 発注曜日3
                       ,CASE WHEN ((4 + 7) - [納品日4] % 7) % 7 = 0 THEN 7 ELSE ((4 + 7) - [納品日4] % 7) % 7 END AS 発注曜日4
                       ,CASE WHEN ((5 + 7) - [納品日5] % 7) % 7 = 0 THEN 7 ELSE ((5 + 7) - [納品日5] % 7) % 7 END AS 発注曜日5
                       ,CASE WHEN ((6 + 7) - [納品日6] % 7) % 7 = 0 THEN 7 ELSE ((6 + 7) - [納品日6] % 7) % 7 END AS 発注曜日6
                       ,CASE WHEN ((7 + 7) - [納品日7] % 7) % 7 = 0 THEN 7 ELSE ((7 + 7) - [納品日7] % 7) % 7 END AS 発注曜日7
                   FROM [M_配送基本2014] WITH(NOLOCK)
                  WHERE [営業所CD] = 0
                    AND [店舗CD]   > 0
                ) AS WK_配送基本
        ON WK_配送基本.[企業CD]      = [WM_配送締時間設定_仕入先].[企業CD]
       AND WK_配送基本.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
       AND WK_配送基本.[店舗CD]      = [WM_配送締時間設定_仕入先].[店舗CD]
       AND WK_配送基本.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
     WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
       AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
       AND [WM_配送締時間設定_仕入先].[納品日] = '9999/99/99'

    /***************************************************
    ■臨時設定の反映（配送設定）■
    ***************************************************/

    --全企業設定
    UPDATE [WM_配送締時間設定_仕入先]
       SET [設定存在フラグ] = 1
          ,[発注日]         = WK_仕入先ｶﾚﾝﾀﾞ.[発注日]
          ,[発注曜日]       = WK_仕入先ｶﾚﾝﾀﾞ.[発注曜日]
          ,[リードタイム]   = DATEDIFF(DAY, [WM_配送締時間設定_仕入先].[納品日], WK_仕入先ｶﾚﾝﾀﾞ.[発注日])
      FROM [WM_配送締時間設定_仕入先]
     INNER JOIN (SELECT [企業CD]
                       ,[仕入先CD]
                       ,[営業所CD]
                       ,[店舗CD]
                       ,[配送ﾊﾟﾀｰﾝCD]
                       ,[納品日]
                       ,[発注日]
                       ,DATEPART(WEEKDAY, CONVERT(DATE, [発注日])) AS 発注曜日
                   FROM [M_仕入先ｶﾚﾝﾀﾞ] WITH(NOLOCK)
                  WHERE [休日区分] = 1
                    AND [企業CD]   = 0
                    AND [営業所CD] = 0
                    AND [店舗CD]   = 0
                ) AS WK_仕入先ｶﾚﾝﾀﾞ
        ON WK_仕入先ｶﾚﾝﾀﾞ.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
       AND WK_仕入先ｶﾚﾝﾀﾞ.[納品日]      = [WM_配送締時間設定_仕入先].[納品日]
       AND (   WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
            OR WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = 99999)
     WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
       AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
       AND [WM_配送締時間設定_仕入先].[納品日] <> '9999/99/99'

    --全営業所設定
    UPDATE [WM_配送締時間設定_仕入先]
       SET [設定存在フラグ] = 1
          ,[発注日]         = WK_仕入先ｶﾚﾝﾀﾞ.[発注日]
          ,[発注曜日]       = WK_仕入先ｶﾚﾝﾀﾞ.[発注曜日]
          ,[リードタイム]   = DATEDIFF(DAY, [WM_配送締時間設定_仕入先].[納品日], WK_仕入先ｶﾚﾝﾀﾞ.[発注日])
      FROM [WM_配送締時間設定_仕入先]
     INNER JOIN (SELECT [企業CD]
                       ,[仕入先CD]
                       ,[営業所CD]
                       ,[店舗CD]
                       ,[配送ﾊﾟﾀｰﾝCD]
                       ,[納品日]
                       ,[発注日]
                       ,DATEPART(WEEKDAY, CONVERT(DATE, [発注日])) AS 発注曜日
                   FROM [M_仕入先ｶﾚﾝﾀﾞ] WITH(NOLOCK)
                  WHERE [休日区分] = 1
                    AND [企業CD]   = 0
                    AND [営業所CD] > 0
                    AND [店舗CD]   = 0
                ) AS WK_仕入先ｶﾚﾝﾀﾞ
        ON WK_仕入先ｶﾚﾝﾀﾞ.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
       AND WK_仕入先ｶﾚﾝﾀﾞ.[営業所CD]    = [WM_配送締時間設定_仕入先].[営業所CD]
       AND WK_仕入先ｶﾚﾝﾀﾞ.[納品日]      = [WM_配送締時間設定_仕入先].[納品日]
       AND (   WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
            OR WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = 99999)
     WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
       AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
       AND [WM_配送締時間設定_仕入先].[納品日] <> '9999/99/99'

    --企業設定
    UPDATE [WM_配送締時間設定_仕入先]
       SET [設定存在フラグ] = 1
          ,[発注日]         = WK_仕入先ｶﾚﾝﾀﾞ.[発注日]
          ,[発注曜日]       = WK_仕入先ｶﾚﾝﾀﾞ.[発注曜日]
          ,[リードタイム]   = DATEDIFF(DAY, [WM_配送締時間設定_仕入先].[納品日], WK_仕入先ｶﾚﾝﾀﾞ.[発注日])
      FROM [WM_配送締時間設定_仕入先]
     INNER JOIN (SELECT [企業CD]
                       ,[仕入先CD]
                       ,[営業所CD]
                       ,[店舗CD]
                       ,[配送ﾊﾟﾀｰﾝCD]
                       ,[納品日]
                       ,[発注日]
                       ,DATEPART(WEEKDAY, CONVERT(DATE, [発注日])) AS 発注曜日
                   FROM [M_仕入先ｶﾚﾝﾀﾞ] WITH(NOLOCK)
                  WHERE [休日区分] = 1
                    AND [営業所CD] = 0
                    AND [店舗CD]   = 0
                ) AS WK_仕入先ｶﾚﾝﾀﾞ
        ON WK_仕入先ｶﾚﾝﾀﾞ.[企業CD]      = [WM_配送締時間設定_仕入先].[企業CD]
       AND WK_仕入先ｶﾚﾝﾀﾞ.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
       AND WK_仕入先ｶﾚﾝﾀﾞ.[納品日]      = [WM_配送締時間設定_仕入先].[納品日]
       AND (   WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
            OR WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = 99999)
     WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
       AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
       AND [WM_配送締時間設定_仕入先].[納品日] <> '9999/99/99'

    --営業所設定
    UPDATE [WM_配送締時間設定_仕入先]
       SET [設定存在フラグ] = 1
          ,[発注日]         = WK_仕入先ｶﾚﾝﾀﾞ.[発注日]
          ,[発注曜日]       = WK_仕入先ｶﾚﾝﾀﾞ.[発注曜日]
          ,[リードタイム]   = DATEDIFF(DAY, [WM_配送締時間設定_仕入先].[納品日], WK_仕入先ｶﾚﾝﾀﾞ.[発注日])
      FROM [WM_配送締時間設定_仕入先]
     INNER JOIN (SELECT [企業CD]
                       ,[仕入先CD]
                       ,[営業所CD]
                       ,[店舗CD]
                       ,[配送ﾊﾟﾀｰﾝCD]
                       ,[納品日]
                       ,[発注日]
                       ,DATEPART(WEEKDAY, CONVERT(DATE, [発注日])) AS 発注曜日
                   FROM [M_仕入先ｶﾚﾝﾀﾞ] WITH(NOLOCK)
                  WHERE [休日区分] = 1
                    AND [営業所CD] > 0
                    AND [店舗CD]   = 0
                ) AS WK_仕入先ｶﾚﾝﾀﾞ
        ON WK_仕入先ｶﾚﾝﾀﾞ.[企業CD]      = [WM_配送締時間設定_仕入先].[企業CD]
       AND WK_仕入先ｶﾚﾝﾀﾞ.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
       AND WK_仕入先ｶﾚﾝﾀﾞ.[営業所CD]    = [WM_配送締時間設定_仕入先].[営業所CD]
       AND WK_仕入先ｶﾚﾝﾀﾞ.[納品日]      = [WM_配送締時間設定_仕入先].[納品日]
       AND (   WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
            OR WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = 99999)
     WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
       AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
       AND [WM_配送締時間設定_仕入先].[納品日] <> '9999/99/99'

    --店舗設定
    UPDATE [WM_配送締時間設定_仕入先]
       SET [設定存在フラグ] = 1
          ,[発注日]         = WK_仕入先ｶﾚﾝﾀﾞ.[発注日]
          ,[発注曜日]       = WK_仕入先ｶﾚﾝﾀﾞ.[発注曜日]
          ,[リードタイム]   = DATEDIFF(DAY, [WM_配送締時間設定_仕入先].[納品日], WK_仕入先ｶﾚﾝﾀﾞ.[発注日])
      FROM [WM_配送締時間設定_仕入先]
     INNER JOIN (SELECT [企業CD]
                       ,[仕入先CD]
                       ,[営業所CD]
                       ,[店舗CD]
                       ,[配送ﾊﾟﾀｰﾝCD]
                       ,[納品日]
                       ,[発注日]
                       ,DATEPART(WEEKDAY, CONVERT(DATE, [発注日])) AS 発注曜日
                   FROM [M_仕入先ｶﾚﾝﾀﾞ] WITH(NOLOCK)
                  WHERE [休日区分] = 1
                    AND [営業所CD] = 0
                    AND [店舗CD]   > 0
                ) AS WK_仕入先ｶﾚﾝﾀﾞ
        ON WK_仕入先ｶﾚﾝﾀﾞ.[企業CD]      = [WM_配送締時間設定_仕入先].[企業CD]
       AND WK_仕入先ｶﾚﾝﾀﾞ.[仕入先CD]    = [WM_配送締時間設定_仕入先].[仕入先CD]
       AND WK_仕入先ｶﾚﾝﾀﾞ.[店舗CD]      = [WM_配送締時間設定_仕入先].[店舗CD]
       AND WK_仕入先ｶﾚﾝﾀﾞ.[納品日]      = [WM_配送締時間設定_仕入先].[納品日]
       AND (   WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD]
            OR WK_仕入先ｶﾚﾝﾀﾞ.[配送ﾊﾟﾀｰﾝCD] = 99999)
     WHERE [WM_配送締時間設定_仕入先].[作成日時] = @varCreateDateTime
       AND [WM_配送締時間設定_仕入先].[AspitID]  = @varAspitID
       AND [WM_配送締時間設定_仕入先].[納品日] <> '9999/99/99'

    /***************************************************
    ■発注締時間の反映（基本・臨時まとめて）■
    ***************************************************/

    --全企業設定
    UPDATE [WM_配送締時間設定_仕入先]
       SET [発注締時間] = TMP.[発注締時間]
      FROM (SELECT リスト.[作成日時]
                  ,リスト.[AspitID]
                  ,リスト.[企業CD]
                  ,リスト.[仕入先CD]
                  ,リスト.[営業所CD]
                  ,リスト.[店舗CD]
                  ,リスト.[配送ﾊﾟﾀｰﾝCD]
                  ,リスト.[納品日]
                  ,リスト.[納品曜日]
                  ,WK_発注締時間.[発注締時間]
                  ,ROW_NUMBER() OVER (PARTITION BY リスト.[企業CD]
                                                  ,リスト.[仕入先CD]
                                                  ,リスト.[営業所CD]
                                                  ,リスト.[店舗CD]
                                                  ,リスト.[配送ﾊﾟﾀｰﾝCD]
                                                  ,リスト.[納品日]
                                                  ,リスト.[納品曜日]
                                          ORDER BY WK_発注締時間.[発注日]
                                                  ,WK_発注締時間.[配送ﾊﾟﾀｰﾝCD]) AS 優先度
      FROM [WM_配送締時間設定_仕入先] AS リスト WITH(NOLOCK)
     INNER JOIN (SELECT [企業CD]
                       ,[仕入先CD]
                       ,[営業所CD]
                       ,[店舗CD]
                       ,[配送ﾊﾟﾀｰﾝCD]
                       ,[発注日]
                       ,[発注曜日]
                       ,[発注締時間]
                   FROM [M_発注締時間] WITH(NOLOCK)
                  WHERE [企業CD]   = 0
                    AND [営業所CD] = 0
                    AND [店舗CD]   = 0
                ) AS WK_発注締時間
        ON WK_発注締時間.[仕入先CD] = リスト.[仕入先CD]
       AND (   (    WK_発注締時間.[発注日]   = '9999/99/99'
                AND WK_発注締時間.[発注曜日] = リスト.[発注曜日])
            OR (    WK_発注締時間.[発注日] <> '9999/99/99'
                AND WK_発注締時間.[発注日] = リスト.[発注日]))
       AND (   WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = リスト.[配送ﾊﾟﾀｰﾝCD]
            OR WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = 99999)
     WHERE リスト.[作成日時] = @varCreateDateTime
       AND リスト.[AspitID]  = @varAspitID
       AND リスト.[設定存在フラグ] = 1
     )  AS TMP
     WHERE [WM_配送締時間設定_仕入先].[作成日時]    = TMP.[作成日時]
       AND [WM_配送締時間設定_仕入先].[AspitID]     = TMP.[AspitID]
       AND [WM_配送締時間設定_仕入先].[企業CD]      = TMP.[企業CD]
       AND [WM_配送締時間設定_仕入先].[仕入先CD]    = TMP.[仕入先CD]
       AND [WM_配送締時間設定_仕入先].[営業所CD]    = TMP.[営業所CD]
       AND [WM_配送締時間設定_仕入先].[店舗CD]      = TMP.[店舗CD]
       AND [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD] = TMP.[配送ﾊﾟﾀｰﾝCD]
       AND [WM_配送締時間設定_仕入先].[納品日]      = TMP.[納品日]
       AND [WM_配送締時間設定_仕入先].[納品曜日]    = TMP.[納品曜日]
       AND TMP.[優先度] = 1

    --全営業所設定
    UPDATE [WM_配送締時間設定_仕入先]
       SET [発注締時間] = TMP.[発注締時間]
      FROM (SELECT リスト.[作成日時]
                  ,リスト.[AspitID]
                  ,リスト.[企業CD]
                  ,リスト.[仕入先CD]
                  ,リスト.[営業所CD]
                  ,リスト.[店舗CD]
                  ,リスト.[配送ﾊﾟﾀｰﾝCD]
                  ,リスト.[納品日]
                  ,リスト.[納品曜日]
                  ,WK_発注締時間.[発注締時間]
                  ,ROW_NUMBER() OVER (PARTITION BY リスト.[企業CD]
                                                  ,リスト.[仕入先CD]
                                                  ,リスト.[営業所CD]
                                                  ,リスト.[店舗CD]
                                                  ,リスト.[配送ﾊﾟﾀｰﾝCD]
                                                  ,リスト.[納品日]
                                                  ,リスト.[納品曜日]
                                          ORDER BY WK_発注締時間.[発注日]
                                                  ,WK_発注締時間.[配送ﾊﾟﾀｰﾝCD]) AS 優先度
      FROM [WM_配送締時間設定_仕入先] AS リスト WITH(NOLOCK)
     INNER JOIN (SELECT [企業CD]
                       ,[仕入先CD]
                       ,[営業所CD]
                       ,[店舗CD]
                       ,[配送ﾊﾟﾀｰﾝCD]
                       ,[発注日]
                       ,[発注曜日]
                       ,[発注締時間]
                   FROM [M_発注締時間] WITH(NOLOCK)
                  WHERE [企業CD]   = 0
                    AND [営業所CD] > 0
                    AND [店舗CD]   = 0
                ) AS WK_発注締時間
        ON WK_発注締時間.[仕入先CD] = リスト.[仕入先CD]
       AND WK_発注締時間.[営業所CD] = リスト.[営業所CD]
       AND (   (    WK_発注締時間.[発注日]   = '9999/99/99'
                AND WK_発注締時間.[発注曜日] = リスト.[発注曜日])
            OR (    WK_発注締時間.[発注日] <> '9999/99/99'
                AND WK_発注締時間.[発注日] = リスト.[発注日]))
       AND (   WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = リスト.[配送ﾊﾟﾀｰﾝCD]
            OR WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = 99999)
     WHERE リスト.[作成日時] = @varCreateDateTime
       AND リスト.[AspitID]  = @varAspitID
       AND リスト.[設定存在フラグ] = 1
     )  AS TMP
     WHERE [WM_配送締時間設定_仕入先].[作成日時]    = TMP.[作成日時]
       AND [WM_配送締時間設定_仕入先].[AspitID]     = TMP.[AspitID]
       AND [WM_配送締時間設定_仕入先].[企業CD]      = TMP.[企業CD]
       AND [WM_配送締時間設定_仕入先].[仕入先CD]    = TMP.[仕入先CD]
       AND [WM_配送締時間設定_仕入先].[営業所CD]    = TMP.[営業所CD]
       AND [WM_配送締時間設定_仕入先].[店舗CD]      = TMP.[店舗CD]
       AND [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD] = TMP.[配送ﾊﾟﾀｰﾝCD]
       AND [WM_配送締時間設定_仕入先].[納品日]      = TMP.[納品日]
       AND [WM_配送締時間設定_仕入先].[納品曜日]    = TMP.[納品曜日]
       AND TMP.[優先度] = 1

    --企業設定
    UPDATE [WM_配送締時間設定_仕入先]
       SET [発注締時間] = TMP.[発注締時間]
      FROM (SELECT リスト.[作成日時]
                  ,リスト.[AspitID]
                  ,リスト.[企業CD]
                  ,リスト.[仕入先CD]
                  ,リスト.[営業所CD]
                  ,リスト.[店舗CD]
                  ,リスト.[配送ﾊﾟﾀｰﾝCD]
                  ,リスト.[納品日]
                  ,リスト.[納品曜日]
                  ,WK_発注締時間.[発注締時間]
                  ,ROW_NUMBER() OVER (PARTITION BY リスト.[企業CD]
                                                  ,リスト.[仕入先CD]
                                                  ,リスト.[営業所CD]
                                                  ,リスト.[店舗CD]
                                                  ,リスト.[配送ﾊﾟﾀｰﾝCD]
                                                  ,リスト.[納品日]
                                                  ,リスト.[納品曜日]
                                          ORDER BY WK_発注締時間.[発注日]
                                                  ,WK_発注締時間.[配送ﾊﾟﾀｰﾝCD]) AS 優先度
      FROM [WM_配送締時間設定_仕入先] AS リスト WITH(NOLOCK)
     INNER JOIN (SELECT [企業CD]
                       ,[仕入先CD]
                       ,[営業所CD]
                       ,[店舗CD]
                       ,[配送ﾊﾟﾀｰﾝCD]
                       ,[発注日]
                       ,[発注曜日]
                       ,[発注締時間]
                   FROM [M_発注締時間] WITH(NOLOCK)
                  WHERE [営業所CD] = 0
                    AND [店舗CD]   = 0
                ) AS WK_発注締時間
        ON WK_発注締時間.[企業CD]   = リスト.[企業CD]
       AND WK_発注締時間.[仕入先CD] = リスト.[仕入先CD]
       AND (   (    WK_発注締時間.[発注日]   = '9999/99/99'
                AND WK_発注締時間.[発注曜日] = リスト.[発注曜日])
            OR (    WK_発注締時間.[発注日] <> '9999/99/99'
                AND WK_発注締時間.[発注日] = リスト.[発注日]))
       AND (   WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = リスト.[配送ﾊﾟﾀｰﾝCD]
            OR WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = 99999)
     WHERE リスト.[作成日時] = @varCreateDateTime
       AND リスト.[AspitID]  = @varAspitID
       AND リスト.[設定存在フラグ] = 1
     )  AS TMP
     WHERE [WM_配送締時間設定_仕入先].[作成日時]    = TMP.[作成日時]
       AND [WM_配送締時間設定_仕入先].[AspitID]     = TMP.[AspitID]
       AND [WM_配送締時間設定_仕入先].[企業CD]      = TMP.[企業CD]
       AND [WM_配送締時間設定_仕入先].[仕入先CD]    = TMP.[仕入先CD]
       AND [WM_配送締時間設定_仕入先].[営業所CD]    = TMP.[営業所CD]
       AND [WM_配送締時間設定_仕入先].[店舗CD]      = TMP.[店舗CD]
       AND [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD] = TMP.[配送ﾊﾟﾀｰﾝCD]
       AND [WM_配送締時間設定_仕入先].[納品日]      = TMP.[納品日]
       AND [WM_配送締時間設定_仕入先].[納品曜日]    = TMP.[納品曜日]
       AND TMP.[優先度] = 1

    --営業所設定
    UPDATE [WM_配送締時間設定_仕入先]
       SET [発注締時間] = TMP.[発注締時間]
      FROM (SELECT リスト.[作成日時]
                  ,リスト.[AspitID]
                  ,リスト.[企業CD]
                  ,リスト.[仕入先CD]
                  ,リスト.[営業所CD]
                  ,リスト.[店舗CD]
                  ,リスト.[配送ﾊﾟﾀｰﾝCD]
                  ,リスト.[納品日]
                  ,リスト.[納品曜日]
                  ,WK_発注締時間.[発注締時間]
                  ,ROW_NUMBER() OVER (PARTITION BY リスト.[企業CD]
                                                  ,リスト.[仕入先CD]
                                                  ,リスト.[営業所CD]
                                                  ,リスト.[店舗CD]
                                                  ,リスト.[配送ﾊﾟﾀｰﾝCD]
                                                  ,リスト.[納品日]
                                                  ,リスト.[納品曜日]
                                          ORDER BY WK_発注締時間.[発注日]
                                                  ,WK_発注締時間.[配送ﾊﾟﾀｰﾝCD]) AS 優先度
      FROM [WM_配送締時間設定_仕入先] AS リスト WITH(NOLOCK)
     INNER JOIN (SELECT [企業CD]
                       ,[仕入先CD]
                       ,[営業所CD]
                       ,[店舗CD]
                       ,[配送ﾊﾟﾀｰﾝCD]
                       ,[発注日]
                       ,[発注曜日]
                       ,[発注締時間]
                   FROM [M_発注締時間] WITH(NOLOCK)
                  WHERE [営業所CD] > 0
                    AND [店舗CD]   = 0
                ) AS WK_発注締時間
        ON WK_発注締時間.[企業CD]   = リスト.[企業CD]
       AND WK_発注締時間.[仕入先CD] = リスト.[仕入先CD]
       AND WK_発注締時間.[営業所CD] = リスト.[営業所CD]
       AND (   (    WK_発注締時間.[発注日]   = '9999/99/99'
                AND WK_発注締時間.[発注曜日] = リスト.[発注曜日])
            OR (    WK_発注締時間.[発注日] <> '9999/99/99'
                AND WK_発注締時間.[発注日] = リスト.[発注日]))
       AND (   WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = リスト.[配送ﾊﾟﾀｰﾝCD]
            OR WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = 99999)
     WHERE リスト.[作成日時] = @varCreateDateTime
       AND リスト.[AspitID]  = @varAspitID
       AND リスト.[設定存在フラグ] = 1
     )  AS TMP
     WHERE [WM_配送締時間設定_仕入先].[作成日時]    = TMP.[作成日時]
       AND [WM_配送締時間設定_仕入先].[AspitID]     = TMP.[AspitID]
       AND [WM_配送締時間設定_仕入先].[企業CD]      = TMP.[企業CD]
       AND [WM_配送締時間設定_仕入先].[仕入先CD]    = TMP.[仕入先CD]
       AND [WM_配送締時間設定_仕入先].[営業所CD]    = TMP.[営業所CD]
       AND [WM_配送締時間設定_仕入先].[店舗CD]      = TMP.[店舗CD]
       AND [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD] = TMP.[配送ﾊﾟﾀｰﾝCD]
       AND [WM_配送締時間設定_仕入先].[納品日]      = TMP.[納品日]
       AND [WM_配送締時間設定_仕入先].[納品曜日]    = TMP.[納品曜日]
       AND TMP.[優先度] = 1

    --店舗設定
    UPDATE [WM_配送締時間設定_仕入先]
       SET [発注締時間] = TMP.[発注締時間]
      FROM (SELECT リスト.[作成日時]
                  ,リスト.[AspitID]
                  ,リスト.[企業CD]
                  ,リスト.[仕入先CD]
                  ,リスト.[営業所CD]
                  ,リスト.[店舗CD]
                  ,リスト.[配送ﾊﾟﾀｰﾝCD]
                  ,リスト.[納品日]
                  ,リスト.[納品曜日]
                  ,WK_発注締時間.[発注締時間]
                  ,ROW_NUMBER() OVER (PARTITION BY リスト.[企業CD]
                                                  ,リスト.[仕入先CD]
                                                  ,リスト.[営業所CD]
                                                  ,リスト.[店舗CD]
                                                  ,リスト.[配送ﾊﾟﾀｰﾝCD]
                                                  ,リスト.[納品日]
                                                  ,リスト.[納品曜日]
                                          ORDER BY WK_発注締時間.[発注日]
                                                  ,WK_発注締時間.[配送ﾊﾟﾀｰﾝCD]) AS 優先度
      FROM [WM_配送締時間設定_仕入先] AS リスト WITH(NOLOCK)
     INNER JOIN (SELECT [企業CD]
                       ,[仕入先CD]
                       ,[営業所CD]
                       ,[店舗CD]
                       ,[配送ﾊﾟﾀｰﾝCD]
                       ,[発注日]
                       ,[発注曜日]
                       ,[発注締時間]
                   FROM [M_発注締時間] WITH(NOLOCK)
                  WHERE [営業所CD] = 0
                    AND [店舗CD]   > 0
                ) AS WK_発注締時間
        ON WK_発注締時間.[企業CD]   = リスト.[企業CD]
       AND WK_発注締時間.[仕入先CD] = リスト.[仕入先CD]
       AND WK_発注締時間.[店舗CD]   = リスト.[店舗CD]
       AND (   (    WK_発注締時間.[発注日]   = '9999/99/99'
                AND WK_発注締時間.[発注曜日] = リスト.[発注曜日])
            OR (    WK_発注締時間.[発注日] <> '9999/99/99'
                AND WK_発注締時間.[発注日] = リスト.[発注日]))
       AND (   WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = リスト.[配送ﾊﾟﾀｰﾝCD]
            OR WK_発注締時間.[配送ﾊﾟﾀｰﾝCD] = 99999)
     WHERE リスト.[作成日時] = @varCreateDateTime
       AND リスト.[AspitID]  = @varAspitID
       AND リスト.[設定存在フラグ] = 1
     )  AS TMP
     WHERE [WM_配送締時間設定_仕入先].[作成日時]    = TMP.[作成日時]
       AND [WM_配送締時間設定_仕入先].[AspitID]     = TMP.[AspitID]
       AND [WM_配送締時間設定_仕入先].[企業CD]      = TMP.[企業CD]
       AND [WM_配送締時間設定_仕入先].[仕入先CD]    = TMP.[仕入先CD]
       AND [WM_配送締時間設定_仕入先].[営業所CD]    = TMP.[営業所CD]
       AND [WM_配送締時間設定_仕入先].[店舗CD]      = TMP.[店舗CD]
       AND [WM_配送締時間設定_仕入先].[配送ﾊﾟﾀｰﾝCD] = TMP.[配送ﾊﾟﾀｰﾝCD]
       AND [WM_配送締時間設定_仕入先].[納品日]      = TMP.[納品日]
       AND [WM_配送締時間設定_仕入先].[納品曜日]    = TMP.[納品曜日]
       AND TMP.[優先度] = 1

    /***************************************************
    ■設定が存在していないレコードは削除■
    ***************************************************/
    DELETE FROM [WM_配送締時間設定_仕入先]
     WHERE [作成日時] = @varCreateDateTime
       AND [AspitID]  = @varAspitID
       AND [設定存在フラグ] = 0
    
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO