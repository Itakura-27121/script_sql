if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PJ_W_DL_TMP_入出荷予定伝票MF作成1]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PJ_W_DL_TMP_入出荷予定伝票MF作成1]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PJ_W_DL_TMP_入出荷予定伝票MF作成1
     @varAspitId                nvarchar(60)
    ,@varCreateDateTime         nvarchar(19)
    ,@numPatternCode            numeric(5,0)
    ,@numStartup                numeric(1,0)
    ,@numFTPShoriFlag           numeric(1, 0)
    ,@varDateColName            nvarchar(50)
    ,@varTargetDateFrom         varchar(10)
    ,@varTargetDateTo           varchar(10)
    ,@varTargetShimeTimeFrom    varchar(5)
    ,@varTargetShimeTimeTo      varchar(5)
    ,@varOutputBeginDate        varchar(10)
    ,@numShiiresakiCode         numeric(8, 0)
    ,@numExistsEigyosho         numeric(1, 0)
    ,@numExistsKigyo            numeric(1, 0)
    ,@numExistsTenpo            numeric(1, 0)
    ,@numExistsBumon            numeric(1, 0)
    ,@numExistsHaisouPattern    numeric(1, 0)
    ,@numShokuzaiCodeKubun      numeric(1, 0)
    ,@varShokuzaiCodeFrom       varchar(13)
    ,@varShokuzaiCodeTo         varchar(13)
    ,@numExistsShokuzaiCode     numeric(1, 0)
    ,@varShokuzaiName           varchar(50)
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PJ_W_DL_TMP_入出荷予定伝票MF作成1]
 *  機能概要    : TMP_入出荷予定伝票MFのデータをW_DL_TMP_入出荷予定伝票MFへ登録
 *  引数        : @varAspitId               : AspitID
 *              : @varCreateDateTime        : 作成日時
 *              : @numPatternCode           : ﾊﾟﾀｰﾝCD
 *              : @numStartup               : 起動タイプ
 *              : @numFTPShoriFlag          : 即受追加_FTP処理フラグ
 *              : @varDateColName           : 対象期間項目名
 *              : @varTargetDateFrom        : 対象期間From
 *              : @varTargetDateTo          : 対象期間To
 *              : @varShimeTimeFrom         : 締時間From
 *              : @varShimeTimeTo           : 締時間To
 *              : @varOutputBeginDate       : 出力対象開始日
 *              : @numShiiresakiCode        : 仕入先コード（起動タイプ = 3 の仕入先抽出に利用　起動タイプ <> 3 のとき値は 0）
 *              : @numExistsEigyosho        : 選択営業所有無
 *              : @numExistsKigyo           : 選択企業有無
 *              : @numExistsTenpo           : 選択店舗有無
 *              : @numExistsBumon           : 選択部門有無
 *              : @numExistsHaisouPattern   : 選択配送ﾊﾟﾀｰﾝ有無
 *              : @numShokuzaiCodeKubun     : 食材コード指定区分
 *              : @varShokuzaiCodeFrom      : 食材コードFrom
 *              : @varShokuzaiCodeTo        : 食材コードTo
 *              : @numExistsShokuzaiCode    : 複数選択食材コード有無
 *              : @varShokuzaiName          : 食材名
 *  戻り値      : 正常終了：0  異常終了：-1
 *  備考        : 
 *  更新履歴    : Rev 18.2.27  No.17_069  受注データダウンロードの機能追加(s-743) 新規作成 by 松尾
 *              : Rev 18.5.29  No.18_029 【ウオクニ様対応含む】使用日対応(s-856)・[摘要CD]、[摘要文言]を追加 by 吉村
 *              : Rev 19.7.8   No.18_015 軽減税率対応(s-57) - ②受発注 by 鈴木
 *              : Rev 22.5.6   No.368 ～ＦＴＰ用データ作成バッチ＿異常終了～ エラーメール対応 by 鈴木
 ************************************************************************/
    
    -- 事前削除
    DELETE FROM [W_DL_TMP_入出荷予定伝票MF]
    WHERE [AspitID] = @varAspitId
    AND [作成日時] = @varCreateDateTime
    AND [パターンCD] = @numPatternCode
    

    DECLARE @agstrQuery             NVARCHAR(MAX)   -- SQL文
    
    -- SQL構築
    SET @agstrQuery = ''
    SET @agstrQuery = @agstrQuery + 'INSERT INTO [W_DL_TMP_入出荷予定伝票MF] '
    SET @agstrQuery = @agstrQuery + '     ( 作成日時 '
    SET @agstrQuery = @agstrQuery + '     , AspitID '
    SET @agstrQuery = @agstrQuery + '     , ﾊﾟﾀｰﾝCD '
    SET @agstrQuery = @agstrQuery + '     , 企業CD '
    SET @agstrQuery = @agstrQuery + '     , 企業伝票番号 '
    SET @agstrQuery = @agstrQuery + '     , 行番号 '
    SET @agstrQuery = @agstrQuery + '     , 企業食材CD '
    SET @agstrQuery = @agstrQuery + '     , 企業食材名称 '
    SET @agstrQuery = @agstrQuery + '     , 業者CD '
    SET @agstrQuery = @agstrQuery + '     , 規格 '
    SET @agstrQuery = @agstrQuery + '     , 業者食材CD '
    SET @agstrQuery = @agstrQuery + '     , 業者食材名称 '
    SET @agstrQuery = @agstrQuery + '     , 単価単位 '
    SET @agstrQuery = @agstrQuery + '     , 発注単位 '
    SET @agstrQuery = @agstrQuery + '     , 店舗仕入単価 '
    SET @agstrQuery = @agstrQuery + '     , 仕入単価 '
    SET @agstrQuery = @agstrQuery + '     , 発注入数 '
    SET @agstrQuery = @agstrQuery + '     , 発注数量 '
    SET @agstrQuery = @agstrQuery + '     , 発注数量_入数考慮 '
    SET @agstrQuery = @agstrQuery + '     , 仕入数量 '
    SET @agstrQuery = @agstrQuery + '     , 店舗仕入金額 '
    SET @agstrQuery = @agstrQuery + '     , 仕入金額 '
    SET @agstrQuery = @agstrQuery + '     , 仕入数量符号 '
    SET @agstrQuery = @agstrQuery + '     , 仕入数量_符号無 '
    SET @agstrQuery = @agstrQuery + '     , 店舗仕入金額_符号無 '
    SET @agstrQuery = @agstrQuery + '     , 仕入金額_符号無 '
    SET @agstrQuery = @agstrQuery + '     , 摘要CD '
    SET @agstrQuery = @agstrQuery + '     , 摘要文言 '
    SET @agstrQuery = @agstrQuery + '     , 消費税区分 '
    SET @agstrQuery = @agstrQuery + '     , 消費税率区分 '
    SET @agstrQuery = @agstrQuery + '     , 税抜単価 '
    SET @agstrQuery = @agstrQuery + '     , 店舗税抜単価 '
    SET @agstrQuery = @agstrQuery + '     , 単価消費税 '
    SET @agstrQuery = @agstrQuery + '     , 店舗単価消費税 '
    SET @agstrQuery = @agstrQuery + '     ) '
    SET @agstrQuery = @agstrQuery + 'SELECT ''' + @varCreateDateTime + ''' AS 作成日時 '
    SET @agstrQuery = @agstrQuery + '     , ''' + @varAspitId + '''AS AspitID '
    SET @agstrQuery = @agstrQuery + '     , '   + CONVERT(varchar, @numPatternCode) + ' AS ﾊﾟﾀｰﾝCD '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.企業CD '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.企業伝票番号 '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.行番号 '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.企業食材CD '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.企業食材名称 '
    SET @agstrQuery = @agstrQuery + '     , IsNull(M_業者企業食材1.業者CD, M_業者企業食材2.業者CD) AS 業者CD'
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.規格 '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.業者食材CD '
    SET @agstrQuery = @agstrQuery + '     , IsNull(M_業者企業食材1.業者食材名称, M_業者企業食材2.業者食材名称) AS 業者食材名称'
    SET @agstrQuery = @agstrQuery + '     , 単価単位.単位名称 AS 単価単位 '
    SET @agstrQuery = @agstrQuery + '     , 発注単位.単位名称 AS 発注単位 '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.店舗仕入単価 '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.仕入単価 '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.発注入数 '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.発注数量 '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.発注数量 * ＭＦ.発注入数 AS 発注数量_入数考慮 '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN W_DL_TMP_入出荷予定伝票HF.伝票区分 = 1 THEN -ＭＦ.仕入数量 ELSE ＭＦ.仕入数量 END AS 仕入数量 '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN W_DL_TMP_入出荷予定伝票HF.伝票区分 = 1 THEN -ＭＦ.店舗仕入金額 ELSE ＭＦ.店舗仕入金額 END AS 店舗仕入金額 '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN W_DL_TMP_入出荷予定伝票HF.伝票区分 = 1 THEN -ＭＦ.仕入金額 ELSE ＭＦ.仕入金額 END AS 仕入金額 '
    SET @agstrQuery = @agstrQuery + '     , CASE WHEN W_DL_TMP_入出荷予定伝票HF.伝票区分 = 1 THEN CASE WHEN ＭＦ.仕入数量 >= 0 THEN ''-'' ELSE '''' END ELSE CASE WHEN ＭＦ.仕入数量 >= 0 THEN '''' ELSE ''-'' END END AS 仕入数量符号 '
    SET @agstrQuery = @agstrQuery + '     , ABS(ＭＦ.仕入数量) AS 仕入数量_符号無 '
    SET @agstrQuery = @agstrQuery + '     , ABS(ＭＦ.店舗仕入金額) AS 店舗仕入金額_符号無 '
    SET @agstrQuery = @agstrQuery + '     , ABS(ＭＦ.仕入金額) AS 仕入金額_符号無 '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.摘要CD'
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.摘要文言'
	SET @agstrQuery = @agstrQuery + '     , ＭＦ.消費税区分 '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.消費税率区分 '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.税抜単価 '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.店舗税抜単価 '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.単価消費税 '
    SET @agstrQuery = @agstrQuery + '     , ＭＦ.店舗単価消費税 '

    SET @agstrQuery = @agstrQuery + '  FROM W_DL_TMP_入出荷予定伝票HF '
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN '
    SET @agstrQuery = @agstrQuery + '       (SELECT 企業CD '
    SET @agstrQuery = @agstrQuery + '             , 企業伝票番号 '
    SET @agstrQuery = @agstrQuery + '             , 行番号 '
    SET @agstrQuery = @agstrQuery + '             , 企業食材CD '
    SET @agstrQuery = @agstrQuery + '             , 企業食材名称'
    SET @agstrQuery = @agstrQuery + '             , 規格 '
    SET @agstrQuery = @agstrQuery + '             , 業者食材CD '
    SET @agstrQuery = @agstrQuery + '             , 店舗仕入単価 '
    SET @agstrQuery = @agstrQuery + '             , 仕入単価 '
    SET @agstrQuery = @agstrQuery + '             , 発注入数 '
    SET @agstrQuery = @agstrQuery + '             , 発注数量 '
    SET @agstrQuery = @agstrQuery + '             , 発注単位 '
    SET @agstrQuery = @agstrQuery + '             , 仕入数量 '
    SET @agstrQuery = @agstrQuery + '             , 単価単位 '
    SET @agstrQuery = @agstrQuery + '             , 店舗仕入金額 '
    SET @agstrQuery = @agstrQuery + '             , 仕入金額 '
    SET @agstrQuery = @agstrQuery + '             , 摘要CD '
    SET @agstrQuery = @agstrQuery + '             , 摘要文言 '
    SET @agstrQuery = @agstrQuery + '             , 消費税区分 '
    SET @agstrQuery = @agstrQuery + '             , 消費税率区分 '
    SET @agstrQuery = @agstrQuery + '             , 税抜単価 '
    SET @agstrQuery = @agstrQuery + '             , 店舗税抜単価 '
    SET @agstrQuery = @agstrQuery + '             , 単価消費税 '
    SET @agstrQuery = @agstrQuery + '             , 店舗単価消費税 '
    SET @agstrQuery = @agstrQuery + '          FROM TMP_入出荷予定伝票MF '
    SET @agstrQuery = @agstrQuery + '         UNION ALL'
    SET @agstrQuery = @agstrQuery + '        SELECT 企業CD '
    SET @agstrQuery = @agstrQuery + '             , 企業伝票番号 '
    SET @agstrQuery = @agstrQuery + '             , 行番号 '
    SET @agstrQuery = @agstrQuery + '             , 企業食材CD '
    SET @agstrQuery = @agstrQuery + '             , 企業食材名称 '
    SET @agstrQuery = @agstrQuery + '             , 規格 '
    SET @agstrQuery = @agstrQuery + '             , 業者食材CD '
    SET @agstrQuery = @agstrQuery + '             , 店舗仕入単価 '
    SET @agstrQuery = @agstrQuery + '             , 仕入単価 '
    SET @agstrQuery = @agstrQuery + '             , 発注入数 '
    SET @agstrQuery = @agstrQuery + '             , 発注数量 '
    SET @agstrQuery = @agstrQuery + '             , 発注単位 '
    SET @agstrQuery = @agstrQuery + '             , 仕入数量 '
    SET @agstrQuery = @agstrQuery + '             , 単価単位 '
    SET @agstrQuery = @agstrQuery + '             , 店舗仕入金額 '
    SET @agstrQuery = @agstrQuery + '             , 仕入金額 '
    SET @agstrQuery = @agstrQuery + '             , 摘要CD '
    SET @agstrQuery = @agstrQuery + '             , 摘要文言 '
    SET @agstrQuery = @agstrQuery + '             , 消費税区分 '
    SET @agstrQuery = @agstrQuery + '             , 消費税率区分 '
    SET @agstrQuery = @agstrQuery + '             , 税抜単価 '
    SET @agstrQuery = @agstrQuery + '             , 店舗税抜単価 '
    SET @agstrQuery = @agstrQuery + '             , 単価消費税 '
    SET @agstrQuery = @agstrQuery + '             , 店舗単価消費税 '
    SET @agstrQuery = @agstrQuery + '          FROM TMP_入出荷予定伝票_即受追加MF '
    SET @agstrQuery = @agstrQuery + '       ) AS ＭＦ '
    SET @agstrQuery = @agstrQuery + '    ON ＭＦ.企業CD = W_DL_TMP_入出荷予定伝票HF.企業CD '
    SET @agstrQuery = @agstrQuery + '   AND ＭＦ.企業伝票番号 = W_DL_TMP_入出荷予定伝票HF.企業伝票番号 '
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN' --通常はこのJOIN条件でデータ取得可能
    SET @agstrQuery = @agstrQuery + '       M_業者企業食材 AS M_業者企業食材1 WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON M_業者企業食材1.企業CD = ＭＦ.企業CD '
    SET @agstrQuery = @agstrQuery + '   AND M_業者企業食材1.業者CD = W_DL_TMP_入出荷予定伝票HF.仕入先CD '
    SET @agstrQuery = @agstrQuery + '   AND M_業者企業食材1.業者食材CD = ＭＦ.業者食材CD '
    SET @agstrQuery = @agstrQuery + '   AND M_業者企業食材1.企業食材CD = ＭＦ.企業食材CD '
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN' --企業食材CD不一致に備えJOIN（イレギューラ？そもそも存在するかは検討が必要）
    SET @agstrQuery = @agstrQuery + '       (SELECT 企業CD'
    SET @agstrQuery = @agstrQuery + '             , 業者CD'
    SET @agstrQuery = @agstrQuery + '             , 業者食材CD'
    SET @agstrQuery = @agstrQuery + '             , MAX(業者食材名称) AS 業者食材名称'
    SET @agstrQuery = @agstrQuery + '          FROM M_業者企業食材 WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '         GROUP BY'
    SET @agstrQuery = @agstrQuery + '               企業CD'
    SET @agstrQuery = @agstrQuery + '             , 業者CD'
    SET @agstrQuery = @agstrQuery + '             , 業者食材CD'
    SET @agstrQuery = @agstrQuery + '       ) AS M_業者企業食材2'
    SET @agstrQuery = @agstrQuery + '    ON M_業者企業食材2.企業CD = ＭＦ.企業CD '
    SET @agstrQuery = @agstrQuery + '   AND M_業者企業食材2.業者CD = W_DL_TMP_入出荷予定伝票HF.仕入先CD '
    SET @agstrQuery = @agstrQuery + '   AND M_業者企業食材2.業者食材CD = ＭＦ.業者食材CD '
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN M_単位 AS 単価単位 WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON 単価単位.単位CD = ＭＦ.単価単位 '
    SET @agstrQuery = @agstrQuery + '  LEFT JOIN M_単位 AS 発注単位  WITH(NOLOCK)'
    SET @agstrQuery = @agstrQuery + '    ON 発注単位.単位CD = ＭＦ.発注単位 '
    SET @agstrQuery = @agstrQuery + ' WHERE W_DL_TMP_入出荷予定伝票HF.作成日時 = ''' + @varCreateDateTime + ''' '
    SET @agstrQuery = @agstrQuery + '   AND W_DL_TMP_入出荷予定伝票HF.AspitID = ''' + @varAspitId + ''' '
    SET @agstrQuery = @agstrQuery + '   AND W_DL_TMP_入出荷予定伝票HF.ﾊﾟﾀｰﾝCD = ' + CONVERT(varchar, @numPatternCode) + ' '
    --食材CDによる絞り込み
    IF @numShokuzaiCodeKubun = 1 --値指定
        IF @varShokuzaiCodeFrom <> ''
            SET @agstrQuery = @agstrQuery + 'AND ＭＦ.業者食材CD = ''' + @varShokuzaiCodeFrom + ''' '
    IF @numShokuzaiCodeKubun = 3 --前方一致
        IF @varShokuzaiCodeFrom <> ''
            SET @agstrQuery = @agstrQuery + 'AND ＭＦ.業者食材CD LIKE ''' + @varShokuzaiCodeFrom + '%'' '
    IF @numShokuzaiCodeKubun = 4 --範囲指定
    BEGIN
        IF @varShokuzaiCodeFrom <> ''
            SET @agstrQuery = @agstrQuery + 'AND ＭＦ.業者食材CD >= ''' + @varShokuzaiCodeFrom + ''' '
        IF @varShokuzaiCodeTo <> ''
            SET @agstrQuery = @agstrQuery + 'AND ＭＦ.業者食材CD <= ''' + @varShokuzaiCodeTo + ''' '
    END
    IF @numShokuzaiCodeKubun = 2 AND @numExistsShokuzaiCode = 1 --複数指定 かつ 入力コード有り
    BEGIN
        IF @numStartup = 1  --画面起動
        BEGIN
            SET @agstrQuery = @agstrQuery + 'AND EXISTS '
            SET @agstrQuery = @agstrQuery + '(SELECT * FROM WJ_受注ﾃﾞｰﾀDL_検索条件_複数選択食材コード WITH(NOLOCK) '
            SET @agstrQuery = @agstrQuery + ' WHERE WJ_受注ﾃﾞｰﾀDL_検索条件_複数選択食材ｺｰﾄﾞ.AspitID = ''' + @varAspitId + ''' '
            SET @agstrQuery = @agstrQuery + ' AND WJ_受注ﾃﾞｰﾀDL_検索条件_複数選択食材ｺｰﾄﾞ.作成日時 = ''' + @varCreateDateTime + ''' '
            SET @agstrQuery = @agstrQuery + ' AND WJ_受注ﾃﾞｰﾀDL_検索条件_複数選択食材ｺｰﾄﾞ.業者食材CD = ＭＦ.業者食材CD) '
        END
        ELSE                --起動タイプ = 2 or 3 or 4 の場合
        BEGIN
            SET @agstrQuery = @agstrQuery + 'AND EXISTS '
            SET @agstrQuery = @agstrQuery + '(SELECT * FROM M_受注ﾃﾞｰﾀDL_検索条件_複数選択食材ｺｰﾄﾞ WITH(NOLOCK) '
            SET @agstrQuery = @agstrQuery + ' WHERE M_受注ﾃﾞｰﾀDL_検索条件_複数選択食材ｺｰﾄﾞ.ﾊﾟﾀｰﾝCD = ' + CONVERT(varchar, @numPatternCode) + ' '
            SET @agstrQuery = @agstrQuery + ' AND M_受注ﾃﾞｰﾀDL_検索条件_複数選択食材ｺｰﾄﾞ.業者食材CD = ＭＦ.業者食材CD) '
        END
    END
    --食材名称による絞り込み
    IF @varShokuzaiName <> ''
        SET @agstrQuery = @agstrQuery + 'AND IsNull(M_業者企業食材1.業者食材名称, M_業者企業食材2.業者食材名称) LIKE ''%' + @varShokuzaiName + '%'' '

    EXEC dbo.P_EXECSQL @agstrQuery, 'PJ_W_DL_TMP_入出荷予定伝票MF作成1'
    
    IF @@error = 0
    BEGIN
	    --[TMP_入出荷予定伝票ｻﾌﾞMF]関連項目の更新
        UPDATE [W_DL_TMP_入出荷予定伝票MF] SET
         [発注書兼納品書番号] = TMP.発注書兼納品書番号
        ,[実施日] = TMP.実施日
        ,[食種名] = TMP.食種名
        ,[提供時間CD] = TMP.提供時間CD
        ,[提供時間名称] = TMP.提供時間名称
        ,[料理名] = TMP.料理名
        ,[発注者] = TMP.発注者
        ,[責任者] = TMP.責任者
         FROM 
        (SELECT
         ＭＦ.[作成日時]
        ,ＭＦ.[AspitID]
        ,ＭＦ.[ﾊﾟﾀｰﾝCD]
        ,ＭＦ.[企業CD]
        ,ＭＦ.[企業伝票番号]
        ,ＭＦ.[行番号]
        ,ｻﾌﾞＭＦ.[発注書兼納品書番号]
        ,ｻﾌﾞＭＦ.[実施日]
        ,ｻﾌﾞＭＦ.[食種名]
        ,ｻﾌﾞＭＦ.[提供時間CD]
        ,[MNT_提供時間].[提供時間名称]
        ,ｻﾌﾞＭＦ.[料理名]
        ,ｻﾌﾞＭＦ.[発注者]
        ,ｻﾌﾞＭＦ.[責任者]
         FROM [W_DL_TMP_入出荷予定伝票MF] AS ＭＦ WITH(NOLOCK)
         LEFT JOIN [TMP_入出荷予定伝票ｻﾌﾞMF]
           AS ｻﾌﾞＭＦ
           ON ｻﾌﾞＭＦ.[企業CD] = ＭＦ.[企業CD]
          AND ｻﾌﾞＭＦ.[企業伝票番号] = ＭＦ.[企業伝票番号]
          AND ｻﾌﾞＭＦ.[行番号] = ＭＦ.[行番号]
         LEFT JOIN [MNT_提供時間] WITH(NOLOCK)
           ON [MNT_提供時間].[企業CD] = ＭＦ.[企業CD]
          AND [MNT_提供時間].[提供時間CD] = ｻﾌﾞＭＦ.[提供時間CD]
         WHERE ＭＦ.[作成日時] = @varCreateDateTime
           AND ＭＦ.[AspitID] = @varAspitId
           AND ＭＦ.[ﾊﾟﾀｰﾝCD] = @numPatternCode
        ) AS TMP
         WHERE [W_DL_TMP_入出荷予定伝票MF].[作成日時] = TMP.[作成日時]
           AND [W_DL_TMP_入出荷予定伝票MF].[AspitID] = TMP.[AspitID]
           AND [W_DL_TMP_入出荷予定伝票MF].[ﾊﾟﾀｰﾝCD] = TMP.[ﾊﾟﾀｰﾝCD]
           AND [W_DL_TMP_入出荷予定伝票MF].[企業CD] = TMP.[企業CD]
           AND [W_DL_TMP_入出荷予定伝票MF].[企業伝票番号] = TMP.[企業伝票番号]
           AND [W_DL_TMP_入出荷予定伝票MF].[行番号] = TMP.[行番号]
        
        RETURN 0
    END
    ELSE
    BEGIN
        RETURN -1
    END

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
