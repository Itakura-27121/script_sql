if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PN_データ連携_履歴登録]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PN_データ連携_履歴登録]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PN_データ連携_履歴登録
     @numShiiresakiCode numeric(8,0)  /* 仕入先CD */
    ,@numPatternId      numeric(4,0)  /* パターンID */
    ,@varSqlWhere       varchar(200)  /* 抽出SQL */
AS
BEGIN

/************************************************************************
 * オブジェクト : ストアドプロシージャ
 * 関数名       : dbo.PN_データ連携_履歴登録
 * 機能概要     : [N_入出荷予定伝票HF_連携ダウンロード履歴]への登録を行うプロシージャ
 * 引数         : numShiiresakiCode : 仕入先CD
 *              : numPatternId      : パターンID
 *              : varSqlWhere       : 抽出SQL
 * 戻値         : 取得レコード
 * 備考         : Rev 14.6.6は日食協フォーマットを想定
 * 更新履歴     : Rev 14.6.6   No.12_012 国分(受発注) 新規作成 吉村
 ************************************************************************/
    DECLARE @agstrQuery       NVARCHAR(MAX) -- SQL文


    --▼▼▼▼▼ DELETE ▼▼▼▼▼
    SET @agstrQuery = ''
    SET @agstrQuery = @agstrQuery + 'DELETE FROM [N_入出荷予定伝票HF_連携ダウンロード履歴]'
    SET @agstrQuery = @agstrQuery + ' WHERE EXISTS '
    SET @agstrQuery = @agstrQuery + '(SELECT * FROM [M_仕入先発注_連携DL対象発注先仕入先]'
    SET @agstrQuery = @agstrQuery + ' INNER JOIN [N_入出荷予定伝票HF] WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + ' ON [N_入出荷予定伝票HF].[発注元仕入先CD] = [M_仕入先発注_連携DL対象発注先仕入先].[仕入先CD]'
    SET @agstrQuery = @agstrQuery + ' AND [N_入出荷予定伝票HF].[発注先仕入先CD] = [M_仕入先発注_連携DL対象発注先仕入先].[発注先仕入先CD]'
    SET @agstrQuery = @agstrQuery + ' WHERE [M_仕入先発注_連携DL対象発注先仕入先].[仕入先CD] = ' + CONVERT(VARCHAR, @numShiiresakiCode)
    SET @agstrQuery = @agstrQuery + ' AND [M_仕入先発注_連携DL対象発注先仕入先].[パターンCD] = ' + CONVERT(VARCHAR, @numPatternId)
    IF @varSqlWhere <> ''
      SET @agstrQuery = @agstrQuery + ' AND ' + @varSqlWhere
    SET @agstrQuery = @agstrQuery + ' AND [N_入出荷予定伝票HF].[発注元仕入先CD] = [N_入出荷予定伝票HF_連携ダウンロード履歴].[発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + ' AND [N_入出荷予定伝票HF].[発注元仕入先買掛伝票番号] = [N_入出荷予定伝票HF_連携ダウンロード履歴].[発注元仕入先買掛伝票番号]'
    SET @agstrQuery = @agstrQuery + ' AND [N_入出荷予定伝票HF].[伝票作成時納品日] = [N_入出荷予定伝票HF_連携ダウンロード履歴].[伝票作成時納品日]'
    SET @agstrQuery = @agstrQuery + ')'

    --▼▼▼▼▼ SQLの内容確認用（通常時コメントアウト） ▼▼▼▼▼
    --SELECT @agstrQuery AS 事前DELETE_SQL_履歴登録

    --▼▼▼▼▼ SQL実行 ▼▼▼▼▼
    EXEC(@agstrQuery)


    --▼▼▼▼▼ INSERT ▼▼▼▼▼
    SET @agstrQuery = ''
    SET @agstrQuery = @agstrQuery + 'INSERT INTO [N_入出荷予定伝票HF_連携ダウンロード履歴] '
    SET @agstrQuery = @agstrQuery + '([発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + ',[発注元仕入先買掛伝票番号]'
    SET @agstrQuery = @agstrQuery + ',[伝票作成時納品日]'
    SET @agstrQuery = @agstrQuery + ',[ﾕｰｻﾞID]'
    SET @agstrQuery = @agstrQuery + ',[更新日付]'
    SET @agstrQuery = @agstrQuery + ')'
    SET @agstrQuery = @agstrQuery + 'SELECT'
    SET @agstrQuery = @agstrQuery + ' [N_入出荷予定伝票HF].[発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + ',[N_入出荷予定伝票HF].[発注元仕入先買掛伝票番号]'
    SET @agstrQuery = @agstrQuery + ',[N_入出荷予定伝票HF].[伝票作成時納品日]'
    SET @agstrQuery = @agstrQuery + ',''tnp080'' AS [ﾕｰｻﾞID]'
    SET @agstrQuery = @agstrQuery + ',Replace(CONVERT(VARCHAR, GETDATE(), 120),''-'',''/'') AS [更新日付]'
    SET @agstrQuery = @agstrQuery + ' FROM [M_仕入先発注_連携DL対象発注先仕入先]'
    SET @agstrQuery = @agstrQuery + ' INNER JOIN [N_入出荷予定伝票HF] WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + ' ON [N_入出荷予定伝票HF].[発注元仕入先CD] = [M_仕入先発注_連携DL対象発注先仕入先].[仕入先CD]'
    SET @agstrQuery = @agstrQuery + ' AND [N_入出荷予定伝票HF].[発注先仕入先CD] = [M_仕入先発注_連携DL対象発注先仕入先].[発注先仕入先CD]'
    SET @agstrQuery = @agstrQuery + ' WHERE [M_仕入先発注_連携DL対象発注先仕入先].[仕入先CD] = ' + CONVERT(VARCHAR, @numShiiresakiCode)
    SET @agstrQuery = @agstrQuery + ' AND [M_仕入先発注_連携DL対象発注先仕入先].[パターンCD] = ' + CONVERT(VARCHAR, @numPatternId)
    IF @varSqlWhere <> ''
      SET @agstrQuery = @agstrQuery + ' AND ' + @varSqlWhere

    --▼▼▼▼▼ SQLの内容確認用（通常時コメントアウト） ▼▼▼▼▼
    --SELECT @agstrQuery AS INSERT_SQL_履歴登録

    --▼▼▼▼▼ SQL実行 ▼▼▼▼▼
    EXEC(@agstrQuery)


END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
