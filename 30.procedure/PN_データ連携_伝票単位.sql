if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PN_データ連携_伝票単位]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PN_データ連携_伝票単位]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PN_データ連携_伝票単位
     @numShiiresakiCode numeric(8,0)  /* 仕入先CD */
    ,@numPatternId      numeric(4,0)  /* パターンID */
    ,@varSqlWhere       varchar(200)  /* 抽出SQL */
AS
BEGIN

/************************************************************************
 * オブジェクト : ストアドプロシージャ
 * 関数名       : dbo.PN_データ連携_伝票単位
 * 機能概要     : 連携用データを取得するプロシージャ（伝票単位）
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
    SET @agstrQuery = @agstrQuery + ',[N_入出荷予定伝票HF].[発注元仕入先買掛伝票番号] AS 伝票キー'
    --【一次店コード】10102906:国分のASPIT仕入先CD
    SET @agstrQuery = @agstrQuery + ',[N_入出荷予定伝票HF].[発注元仕入先CD] AS 発注元仕入先CD'
    --【出荷No】伝票番号(AS99999)
    SET @agstrQuery = @agstrQuery + ',CASE WHEN ISNULL([N_入出荷予定伝票HF].[訂正元買掛伝票番号], '''') = '''''
    SET @agstrQuery = @agstrQuery + ' THEN [N_入出荷予定伝票HF].[発注元仕入先買掛伝票番号]'
    SET @agstrQuery = @agstrQuery + ' ELSE [N_入出荷予定伝票HF].[訂正元買掛伝票番号]'
    SET @agstrQuery = @agstrQuery + ' END AS 出荷No'
    SET @agstrQuery = @agstrQuery + ',[N_入出荷予定伝票HF].[伝票作成時納品日]'
    --【補助伝票No】得意先管理発注No
    SET @agstrQuery = @agstrQuery + ',伝票MF.[発注元受信伝票番号] AS 発注元受信伝票番号'
    --【出荷区分】00:通常伝票 11:赤黒の赤伝票 02:赤黒の黒伝票
    SET @agstrQuery = @agstrQuery + ',CASE [N_入出荷予定伝票HF].[伝票区分]'
    SET @agstrQuery = @agstrQuery + ' WHEN 1'
    SET @agstrQuery = @agstrQuery + ' THEN (CASE WHEN ISNULL([N_入出荷予定伝票HF].[訂正元買掛伝票番号], '''') = '''' THEN ''00'' ELSE ''02'' END)'
    SET @agstrQuery = @agstrQuery + ' WHEN 2'
    SET @agstrQuery = @agstrQuery + ' THEN ''11'''
    SET @agstrQuery = @agstrQuery + ' END AS 出荷区分'
    --【メーカー計上日・出荷月日】YYMMDD（伝票の納品日）
    SET @agstrQuery = @agstrQuery + ',RIGHT(REPLACE([N_入出荷予定伝票HF].[納品日], ''/'', ''''), 6) AS 納品日'
    --【二次店コード】納品先企業CD or 中帳合仕入先CD ※国分管理CD
    SET @agstrQuery = @agstrQuery + ',CASE WHEN ISNULL(中帳合情報_自社管理_仕入先.[取引仕入先自社管理CD], 中帳合情報_仕入先マスタ.[仕入先CD]) IS NULL'
    SET @agstrQuery = @agstrQuery + ' THEN CONVERT(VARCHAR(12), ISNULL(納品先情報_自社管理_企業.[企業自社管理CD], 納品先情報_企業マスタ.[企業CD]))'
    SET @agstrQuery = @agstrQuery + ' ELSE CONVERT(VARCHAR(12), ISNULL(中帳合情報_自社管理_仕入先.[取引仕入先自社管理CD], 中帳合情報_仕入先マスタ.[仕入先CD]))'
    SET @agstrQuery = @agstrQuery + ' END AS 二次店コード'
    --【三次店コード】納品先企業CD ※中帳合が存在する場合のみ
    SET @agstrQuery = @agstrQuery + ',CASE WHEN ISNULL(中帳合情報_自社管理_仕入先.[取引仕入先自社管理CD], 中帳合情報_仕入先マスタ.[仕入先CD]) IS NULL'
    SET @agstrQuery = @agstrQuery + ' THEN '''''
    SET @agstrQuery = @agstrQuery + ' ELSE CONVERT(VARCHAR(12), ISNULL(納品先情報_自社管理_企業.[企業自社管理CD], 納品先情報_企業マスタ.[企業CD]))'
    SET @agstrQuery = @agstrQuery + ' END AS 三次店コード'
    --≪二次店用項目≫
    --【社名、店名、取引先名】店舗マスタの店舗名称、または営業所マスタの営業所名称
    SET @agstrQuery = @agstrQuery + ',CASE WHEN ISNULL(中帳合情報_自社管理_仕入先.[取引仕入先自社管理CD], 中帳合情報_営業所マスタ.[営業所CD]) IS NULL'
    SET @agstrQuery = @agstrQuery + ' THEN CONVERT(VARCHAR(40), 納品先情報_店舗マスタ.[店舗名称])'
    SET @agstrQuery = @agstrQuery + ' ELSE CONVERT(VARCHAR(40), 中帳合情報_営業所マスタ.[営業所名称])'
    SET @agstrQuery = @agstrQuery + ' END AS 二次店名称'
    SET @agstrQuery = @agstrQuery + ',CASE WHEN ISNULL(中帳合情報_自社管理_仕入先.[取引仕入先自社管理CD], 中帳合情報_営業所マスタ.[営業所CD]) IS NULL'
    SET @agstrQuery = @agstrQuery + ' THEN CONVERT(VARCHAR(40), 納品先情報_店舗マスタ.[店舗ｶﾅ名称])'
    SET @agstrQuery = @agstrQuery + ' ELSE CONVERT(VARCHAR(40), 中帳合情報_営業所マスタ.[営業所ｶﾅ名称])'
    SET @agstrQuery = @agstrQuery + ' END AS 二次店名称カナ'
    --【住所】店舗マスタの住所、または営業所マスタの住所
    SET @agstrQuery = @agstrQuery + ',CASE WHEN ISNULL(中帳合情報_自社管理_仕入先.[取引仕入先自社管理CD], 中帳合情報_営業所マスタ.[営業所CD]) IS NULL'
    SET @agstrQuery = @agstrQuery + ' THEN CONVERT(VARCHAR(56), 納品先情報_店舗マスタ.[所在地1] + (CASE WHEN ISNULL(納品先情報_店舗マスタ.[所在地2], '''') = '''' THEN '''' ELSE '' '' + 納品先情報_店舗マスタ.[所在地2] END))'
    SET @agstrQuery = @agstrQuery + ' ELSE CONVERT(VARCHAR(56), 中帳合情報_営業所マスタ.[所在地1] + (CASE WHEN ISNULL(中帳合情報_営業所マスタ.[所在地2], '''') = '''' THEN '''' ELSE '' '' + 中帳合情報_営業所マスタ.[所在地2] END))'
    SET @agstrQuery = @agstrQuery + ' END AS 二次店住所'
    --≪三次店用項目≫
    --【社名、店名、取引先名】店舗マスタの店舗名称、または営業所マスタの営業所名称
    SET @agstrQuery = @agstrQuery + ',CASE WHEN ISNULL(中帳合情報_自社管理_仕入先.[取引仕入先自社管理CD], 中帳合情報_営業所マスタ.[営業所CD]) IS NULL'
    SET @agstrQuery = @agstrQuery + ' THEN '''''
    SET @agstrQuery = @agstrQuery + ' ELSE CONVERT(VARCHAR(40), 納品先情報_店舗マスタ.[店舗名称])'
    SET @agstrQuery = @agstrQuery + ' END AS 三次店名称'
    SET @agstrQuery = @agstrQuery + ',CASE WHEN ISNULL(中帳合情報_自社管理_仕入先.[取引仕入先自社管理CD], 中帳合情報_営業所マスタ.[営業所CD]) IS NULL'
    SET @agstrQuery = @agstrQuery + ' THEN '''''
    SET @agstrQuery = @agstrQuery + ' ELSE CONVERT(VARCHAR(40), 納品先情報_店舗マスタ.[店舗ｶﾅ名称])'
    SET @agstrQuery = @agstrQuery + ' END AS 三次店名称カナ'
    --【住所】店舗マスタの住所、または営業所マスタの住所
    SET @agstrQuery = @agstrQuery + ',CASE WHEN ISNULL(中帳合情報_自社管理_仕入先.[取引仕入先自社管理CD], 中帳合情報_営業所マスタ.[営業所CD]) IS NULL'
    SET @agstrQuery = @agstrQuery + ' THEN '''''
    SET @agstrQuery = @agstrQuery + ' ELSE CONVERT(VARCHAR(56), 納品先情報_店舗マスタ.[所在地1] + (CASE WHEN ISNULL(納品先情報_店舗マスタ.[所在地2], '''') = '''' THEN '''' ELSE '' '' + 納品先情報_店舗マスタ.[所在地2] END))'
    SET @agstrQuery = @agstrQuery + ' END AS 三次店住所'


    --▼▼▼▼▼ FROM 句 ▼▼▼▼▼
    SET @agstrQuery = @agstrQuery + '  FROM [M_仕入先発注_連携DL対象発注先仕入先] WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + ' INNER JOIN'
    SET @agstrQuery = @agstrQuery + '       [N_入出荷予定伝票HF] WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON [N_入出荷予定伝票HF].[発注元仕入先CD] = [M_仕入先発注_連携DL対象発注先仕入先].[仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND [N_入出荷予定伝票HF].[発注先仕入先CD] = [M_仕入先発注_連携DL対象発注先仕入先].[発注先仕入先CD]'
    SET @agstrQuery = @agstrQuery + ' INNER JOIN '
    SET @agstrQuery = @agstrQuery + '       (SELECT DISTINCT'
    SET @agstrQuery = @agstrQuery + '               [発注元仕入先CD],[発注元仕入先買掛伝票番号],[伝票作成時納品日]'
    SET @agstrQuery = @agstrQuery + '             , [帳合先仕入先CD],[帳合先営業所CD]'
    SET @agstrQuery = @agstrQuery + '             , [納品先企業CD],[納品先店舗CD]'
    SET @agstrQuery = @agstrQuery + '             , [発注元受信伝票番号]'
    SET @agstrQuery = @agstrQuery + '          FROM [N_入出荷予定伝票MF] WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '       ) AS 伝票MF'
    SET @agstrQuery = @agstrQuery + '    ON 伝票MF.[発注元仕入先CD] = [N_入出荷予定伝票HF].[発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND 伝票MF.[発注元仕入先買掛伝票番号] = [N_入出荷予定伝票HF].[発注元仕入先買掛伝票番号]'
    SET @agstrQuery = @agstrQuery + '   AND 伝票MF.[伝票作成時納品日] = [N_入出荷予定伝票HF].[伝票作成時納品日]'
    --▽▽▽▽▽ 発注先情報 JOIN ▽▽▽▽▽
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_仕入先] AS 発注先情報_仕入先マスタ WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON 発注先情報_仕入先マスタ.[仕入先CD] = [N_入出荷予定伝票HF].[発注先仕入先CD]'
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_仕入先営業所] AS 発注先情報_営業所マスタ WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON 発注先情報_営業所マスタ.[仕入先CD] = [N_入出荷予定伝票HF].[発注先仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND 発注先情報_営業所マスタ.[営業所CD] = [N_入出荷予定伝票HF].[発注先営業所CD]'
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_自社管理情報_仕入先ﾕｰｻﾞ_取引仕入先] AS 発注先情報_自社管理_仕入先 WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON 発注先情報_自社管理_仕入先.[仕入先CD] = [N_入出荷予定伝票HF].[発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND 発注先情報_自社管理_仕入先.[取引仕入先CD] = [N_入出荷予定伝票HF].[発注先仕入先CD]'
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_自社管理情報_仕入先ﾕｰｻﾞ_取引営業所] AS 発注先情報_自社管理_営業所 WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON 発注先情報_自社管理_営業所.[仕入先CD] = [N_入出荷予定伝票HF].[発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND 発注先情報_自社管理_営業所.[取引仕入先CD] = [N_入出荷予定伝票HF].[発注先仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND 発注先情報_自社管理_営業所.[取引営業所CD] = [N_入出荷予定伝票HF].[発注先営業所CD]'
    --▽▽▽▽▽ 中帳合情報 JOIN ▽▽▽▽▽
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_仕入先] AS 中帳合情報_仕入先マスタ WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON 中帳合情報_仕入先マスタ.[仕入先CD] = 伝票MF.[帳合先仕入先CD]'
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_仕入先営業所] AS 中帳合情報_営業所マスタ WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON 中帳合情報_営業所マスタ.[仕入先CD] = 伝票MF.[帳合先仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND 中帳合情報_営業所マスタ.[営業所CD] = 伝票MF.[帳合先営業所CD]'
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_自社管理情報_仕入先ﾕｰｻﾞ_取引仕入先] AS 中帳合情報_自社管理_仕入先'
    SET @agstrQuery = @agstrQuery + '    ON 中帳合情報_自社管理_仕入先.[仕入先CD] = 伝票MF.[発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND 中帳合情報_自社管理_仕入先.[取引仕入先CD] = 伝票MF.[帳合先仕入先CD]'
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_自社管理情報_仕入先ﾕｰｻﾞ_取引営業所] AS 中帳合情報_自社管理_営業所'
    SET @agstrQuery = @agstrQuery + '    ON 中帳合情報_自社管理_営業所.[仕入先CD] = 伝票MF.[発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND 中帳合情報_自社管理_営業所.[取引仕入先CD] = 伝票MF.[帳合先仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND 中帳合情報_自社管理_営業所.[取引営業所CD] = 伝票MF.[帳合先営業所CD]'
    --▽▽▽▽▽ 納品先情報 JOIN ▽▽▽▽▽
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_企業] AS 納品先情報_企業マスタ WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON 納品先情報_企業マスタ.[企業CD] = 伝票MF.[納品先企業CD]'
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_店舗] AS 納品先情報_店舗マスタ WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON 納品先情報_店舗マスタ.[企業CD] = 伝票MF.[納品先企業CD]'
    SET @agstrQuery = @agstrQuery + '   AND 納品先情報_店舗マスタ.[店舗CD] = 伝票MF.[納品先店舗CD]'
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_自社管理情報_仕入先ﾕｰｻﾞ_企業] AS 納品先情報_自社管理_企業 WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON 納品先情報_自社管理_企業.[仕入先CD] = 伝票MF.[発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND 納品先情報_自社管理_企業.[企業CD] = 伝票MF.[納品先企業CD]'
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN [M_自社管理情報_仕入先ﾕｰｻﾞ_店舗] AS 納品先情報_自社管理_店舗 WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON 納品先情報_自社管理_店舗.[仕入先CD] = 伝票MF.[発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + '   AND 納品先情報_自社管理_店舗.[企業CD] = 伝票MF.[納品先企業CD]'
    SET @agstrQuery = @agstrQuery + '   AND 納品先情報_自社管理_店舗.[店舗CD] = 伝票MF.[納品先店舗CD]'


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
    SET @agstrQuery = @agstrQuery + ' [N_入出荷予定伝票HF].[発注元仕入先CD]'
    SET @agstrQuery = @agstrQuery + ',[N_入出荷予定伝票HF].[発注元仕入先買掛伝票番号]'


    --▼▼▼▼▼ SQLの内容確認用（通常時コメントアウト） ▼▼▼▼▼
    --SELECT @agstrQuery AS SELECT_SQL_伝票単位

    --▼▼▼▼▼ SQL実行 ▼▼▼▼▼
    EXEC(@agstrQuery)


END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
