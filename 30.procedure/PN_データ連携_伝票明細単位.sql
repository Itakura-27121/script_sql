if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PN_データ連携_伝票明細単位]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PN_データ連携_伝票明細単位]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PN_データ連携_伝票明細単位
     @numShiiresakiCode numeric(8,0)  /* 仕入先CD */
    ,@numPatternId      numeric(4,0)  /* パターンID */
    ,@varSqlWhere       varchar(200)  /* 抽出SQL */
AS
BEGIN

/************************************************************************
 * オブジェクト : ストアドプロシージャ
 * 関数名       : dbo.PN_データ連携_伝票明細単位
 * 機能概要     : 連携用データを取得するプロシージャ（伝票明細単位）
 * 引数         : numShiiresakiCode : 仕入先CD
 *              : numPatternId      : パターンID
 *              : varSqlWhere       : 抽出SQL
 * 戻値         : 取得レコード
 * 備考         : Rev 14.6.6は日食協フォーマットを想定
 * 更新履歴     : Rev 14.6.6   No.12_012 国分(受発注) 新規作成 吉村
 ************************************************************************/
    DECLARE @agstrQuery       NVARCHAR(MAX) -- SQL文


    SET @agstrQuery = ''
    SET @agstrQuery = @agstrQuery + 'SELECT'
    -- 【仕入先CD・パターンCD】検索用・【伝票キー】伝票単位データとのブレークキー
    SET @agstrQuery = @agstrQuery + ' [M_仕入先発注_連携DL対象発注先仕入先].[仕入先CD]'
    SET @agstrQuery = @agstrQuery + ',[M_仕入先発注_連携DL対象発注先仕入先].[パターンCD]'
    SET @agstrQuery = @agstrQuery + ',[N_入出荷予定伝票MF].[発注元仕入先買掛伝票番号] AS 伝票キー'
    SET @agstrQuery = @agstrQuery + ',[N_入出荷予定伝票MF].[発注元仕入先CD]'
    --【発注No】伝票番号(AS99999)
    SET @agstrQuery = @agstrQuery + ',CASE WHEN ISNULL([N_入出荷予定伝票HF].[訂正元買掛伝票番号], '''') = '''''
    SET @agstrQuery = @agstrQuery + ' THEN [N_入出荷予定伝票HF].[発注元仕入先買掛伝票番号]'
    SET @agstrQuery = @agstrQuery + ' ELSE [N_入出荷予定伝票HF].[訂正元買掛伝票番号]'
    SET @agstrQuery = @agstrQuery + ' END AS 発注No'
    --【伝票行No】伝票の明細行番号
    SET @agstrQuery = @agstrQuery + ',[N_入出荷予定伝票MF].[行番号] AS 明細行番号'
    --【商品コード】
    SET @agstrQuery = @agstrQuery + ',[N_入出荷予定伝票MF].[発注元仕入先食材CD] AS 商品コード'
    --【商品名（カナ）】
    SET @agstrQuery = @agstrQuery + ',[M_業者食材].[食材ｶﾅ名] AS 商品名_カナ'
    --【入数】
    SET @agstrQuery = @agstrQuery + ',[M_業者食材].[入数] AS 入数'
    --【数量】
    SET @agstrQuery = @agstrQuery + ',[N_入出荷予定伝票MF].[数量] AS 数量'
    --【単位】1:ケース 3:バラ
    SET @agstrQuery = @agstrQuery + ',CASE [N_入出荷予定伝票MF].[単位区分] WHEN 1 THEN 1 WHEN 2 THEN 3 END AS 単位'


    --▼▼▼▼▼ FROM 句 ▼▼▼▼▼
    SET @agstrQuery = @agstrQuery + '  FROM [M_仕入先発注_連携DL対象発注先仕入先] WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + ' INNER JOIN [N_入出荷予定伝票HF] WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON [N_入出荷予定伝票HF].[発注元仕入先CD] = [M_仕入先発注_連携DL対象発注先仕入先].[仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND [N_入出荷予定伝票HF].[発注先仕入先CD] = [M_仕入先発注_連携DL対象発注先仕入先].[発注先仕入先CD]'
    SET @agstrQuery = @agstrQuery + ' INNER JOIN [N_入出荷予定伝票MF] WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON [N_入出荷予定伝票MF].[発注元仕入先CD] = [N_入出荷予定伝票HF].[発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND [N_入出荷予定伝票MF].[発注元仕入先買掛伝票番号] = [N_入出荷予定伝票HF].[発注元仕入先買掛伝票番号]'
    SET @agstrQuery = @agstrQuery + '   AND [N_入出荷予定伝票MF].[伝票作成時納品日] = [N_入出荷予定伝票HF].[伝票作成時納品日]'
    SET @agstrQuery = @agstrQuery + '   AND [N_入出荷予定伝票MF].[数量] <> 0'
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_業者食材] WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON [M_業者食材].[仕入先CD] = [N_入出荷予定伝票MF].[発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND [M_業者食材].[仕入先食材CD] = [N_入出荷予定伝票MF].[発注元仕入先食材CD]'

    --▼▼▼▼▼ WHERE句 ▼▼▼▼▼
    SET @agstrQuery = @agstrQuery + ' WHERE [M_仕入先発注_連携DL対象発注先仕入先].[仕入先CD] = ' + CONVERT(VARCHAR, @numShiiresakiCode)
    SET @agstrQuery = @agstrQuery + '   AND [M_仕入先発注_連携DL対象発注先仕入先].[パターンCD] = ' + CONVERT(VARCHAR, @numPatternId)
    SET @agstrQuery = @agstrQuery + '   AND NOT EXISTS'
    SET @agstrQuery = @agstrQuery + '       (SELECT *'
    SET @agstrQuery = @agstrQuery + '          FROM N_入出荷予定伝票HF_連携ダウンロード履歴'
    SET @agstrQuery = @agstrQuery + '         WHERE N_入出荷予定伝票HF_連携ダウンロード履歴.発注元仕入先CD = N_入出荷予定伝票HF.発注元仕入先CD'
    SET @agstrQuery = @agstrQuery + '           AND N_入出荷予定伝票HF_連携ダウンロード履歴.発注元仕入先買掛伝票番号 = N_入出荷予定伝票HF.発注元仕入先買掛伝票番号'
    SET @agstrQuery = @agstrQuery + '           AND N_入出荷予定伝票HF_連携ダウンロード履歴.伝票作成時納品日= N_入出荷予定伝票HF.伝票作成時納品日'
    SET @agstrQuery = @agstrQuery + '       )'
    IF @varSqlWhere <> ''
        SET @agstrQuery = @agstrQuery + '   AND ' + @varSqlWhere


    --▼▼▼▼▼ ORDER BY 句 ▼▼▼▼▼
    SET @agstrQuery = @agstrQuery + ' ORDER BY'
    SET @agstrQuery = @agstrQuery + ' [N_入出荷予定伝票MF].[発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + ',[N_入出荷予定伝票MF].[発注元仕入先買掛伝票番号]'
    SET @agstrQuery = @agstrQuery + ',[N_入出荷予定伝票MF].[行番号]'


    --▼▼▼▼▼ SQLの内容確認用（通常時コメントアウト） ▼▼▼▼▼
    --SELECT @agstrQuery AS SELECT_SQL_伝票明細単位

    --▼▼▼▼▼ SQL実行 ▼▼▼▼▼
    EXEC(@agstrQuery)


END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
