if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PN_データ連携_ファイル単位]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PN_データ連携_ファイル単位]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PN_データ連携_ファイル単位
     @numShiiresakiCode numeric(8,0)  /* 仕入先CD */
    ,@numPatternId      numeric(4,0)  /* パターンID */
    ,@varSqlWhere       varchar(200)  /* 抽出SQL */
AS
BEGIN

/************************************************************************
 * オブジェクト : ストアドプロシージャ
 * 関数名       : dbo.PN_データ連携_ファイル単位
 * 機能概要     : 連携用データを取得するプロシージャ（ファイル単位）
 * 引数         : numShiiresakiCode : 仕入先CD
 *              : numPatternId      : パターンID
 *              : varSqlWhere       : 抽出SQL
 * 戻値         : 取得レコード
 * 備考         : Rev 14.6.6は日食協フォーマットを想定
 * 更新履歴     : Rev 14.6.6   No.12_012 国分(受発注) 新規作成 吉村
 ************************************************************************/
    DECLARE @agstrQuery       NVARCHAR(MAX) -- SQL文


    SET @agstrQuery = ''
    SET @agstrQuery = @agstrQuery + 'SELECT TOP 1'
    -- 【仕入先CD・パターンCD】検索用
    SET @agstrQuery = @agstrQuery + '       [M_仕入先発注_連携DL対象発注先仕入先].[仕入先CD]'
    SET @agstrQuery = @agstrQuery + '     , [M_仕入先発注_連携DL対象発注先仕入先].[パターンCD]'
    SET @agstrQuery = @agstrQuery + '     , [M_仕入先発注_連携DL対象発注先仕入先].[仕入先CD] AS 発注元仕入先CD'
    --【データ有無サイン】△:データあり 1:データ無し（伝票が存在しない場合データ無し）
    --SET @agstrQuery = @agstrQuery + ',CASE WHEN TMP.[発注元仕入先CD] IS NULL'
    --SET @agstrQuery = @agstrQuery + ' THEN ''1''' -- データ無し
    --SET @agstrQuery = @agstrQuery + ' ELSE '' ''' -- データあり
    --SET @agstrQuery = @agstrQuery + ' END AS データ有無サイン'

    --▼▼▼▼▼ FROM 句 ▼▼▼▼▼
    SET @agstrQuery = @agstrQuery + '  FROM [M_仕入先発注_連携DL対象発注先仕入先] WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN '
    SET @agstrQuery = @agstrQuery + '       (SELECT TOP 1 '
    SET @agstrQuery = @agstrQuery + '               [N_入出荷予定伝票HF].[発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + '             , [N_入出荷予定伝票HF].[発注先仕入先CD]'
    SET @agstrQuery = @agstrQuery + '          FROM [N_入出荷予定伝票HF] WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '         INNER JOIN [N_入出荷予定伝票MF] WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '            ON [N_入出荷予定伝票MF].[発注元仕入先CD] = [N_入出荷予定伝票HF].[発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + '           AND [N_入出荷予定伝票MF].[発注元仕入先買掛伝票番号] = [N_入出荷予定伝票HF].[発注元仕入先買掛伝票番号]'
    SET @agstrQuery = @agstrQuery + '           AND [N_入出荷予定伝票MF].[伝票作成時納品日] = [N_入出荷予定伝票HF].[伝票作成時納品日]'
    SET @agstrQuery = @agstrQuery + '         WHERE NOT EXISTS'
    SET @agstrQuery = @agstrQuery + '               (SELECT *'
    SET @agstrQuery = @agstrQuery + '                  FROM N_入出荷予定伝票HF_連携ダウンロード履歴'
    SET @agstrQuery = @agstrQuery + '                 WHERE N_入出荷予定伝票HF_連携ダウンロード履歴.発注元仕入先CD = N_入出荷予定伝票HF.発注元仕入先CD'
    SET @agstrQuery = @agstrQuery + '                   AND N_入出荷予定伝票HF_連携ダウンロード履歴.発注元仕入先買掛伝票番号 = N_入出荷予定伝票HF.発注元仕入先買掛伝票番号'
    SET @agstrQuery = @agstrQuery + '                   AND N_入出荷予定伝票HF_連携ダウンロード履歴.伝票作成時納品日= N_入出荷予定伝票HF.伝票作成時納品日'
    SET @agstrQuery = @agstrQuery + '               )'
    IF @varSqlWhere <> ''
        SET @agstrQuery = @agstrQuery + '           AND ' + @varSqlWhere
    SET @agstrQuery = @agstrQuery + '       ) AS TMP'
    SET @agstrQuery = @agstrQuery + '    ON TMP.[発注元仕入先CD] = [M_仕入先発注_連携DL対象発注先仕入先].[仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND TMP.[発注先仕入先CD] = [M_仕入先発注_連携DL対象発注先仕入先].[発注先仕入先CD]'
    --▼▼▼▼▼ WHERE句 ▼▼▼▼▼
    SET @agstrQuery = @agstrQuery + ' WHERE [M_仕入先発注_連携DL対象発注先仕入先].[仕入先CD] = ' + CONVERT(VARCHAR, @numShiiresakiCode)
    SET @agstrQuery = @agstrQuery + '   AND [M_仕入先発注_連携DL対象発注先仕入先].[パターンCD] = ' + CONVERT(VARCHAR, @numPatternId)


    --▼▼▼▼▼ SQLの内容確認用（通常時コメントアウト） ▼▼▼▼▼
    --SELECT @agstrQuery AS SELECT_SQL_ファイル単位

    --▼▼▼▼▼ SQL実行 ▼▼▼▼▼
    EXEC(@agstrQuery)


END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
