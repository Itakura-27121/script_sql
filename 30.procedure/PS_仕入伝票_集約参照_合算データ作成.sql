SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PS_仕入伝票_集約参照_合算データ作成
GO

CREATE  PROCEDURE PS_仕入伝票_集約参照_合算データ作成
      @CreateDateTime   varchar(26)      -- 作成日時
    , @AspitId          nvarchar(60)     -- AspitID
    , @JyokenDateKbn    numeric(1, 0)    -- 日付条件の区分（1:日付範囲指定、2:月指定、3:月指定（前後6日も含む））
    , @JyokenDate       nvarchar(20)     -- 日付範囲指定の場合にセットされる。（YYYY/MM/DDYYYY/MM/DD）※前半10文字がFrom日付、後半10文字がTo日付
    , @JyokenGetsudo    nvarchar(7)      -- 月度の場合にセットされる。（YYYY/MM）
    , @TargetKbn        numeric(1, 0)    -- 集約対象の区分（1:仕入伝票のみ、2:仕入日次実績のみ、3:仕入伝票＋仕入日次実績）
AS
/************************************************************************
 *  オブジェクト: [PS_仕入伝票_集約参照_合算データ作成]
 *  機能概要    : 仕入データの集約表示設定に従い「W_S_仕入伝票HF_集約参照_合算データ」にデータを登録する
 *  引数        : 上記参照
 *  戻り値      : エラーコード（正常時 0）
 *  備考        : 
 *  更新履歴    : Rev 21.4.6   No.175 FC機能の強化（FCザーとFCジー間データの合算と閲覧権限設定を設ける）（s-1075） 新規作成 by 鈴木
 ************************************************************************/
SET NoCount ON
DECLARE @Query             varchar(MAX)   -- SQL文
DECLARE @KigyoCd           varchar(8)     -- 企業CD
DECLARE @KigyoCdCsv        varchar(500)   -- 企業CDのCSV
DECLARE @JyokenDateFrom    varchar(10)    -- 日付範囲From
DECLARE @JyokenDateTo      varchar(10)    -- 日付範囲To

/*
 企業CDのCSVを取得
 */
SET @KigyoCdCsv = ''
DECLARE csrKigyoList CURSOR FOR
SELECT DISTINCT Convert(Varchar, 企業CD)
  FROM W_バッチ連携抽出条件_選択店舗 WK WITH(NOLOCK)
 WHERE WK.作成日時 = @CreateDateTime
   AND WK.AspitID  = @AspitId
 UNION 
SELECT DISTINCT Convert(Varchar, MNT.合算企業CD)
  FROM W_バッチ連携抽出条件_選択店舗 WK WITH(NOLOCK)
 INNER JOIN
       MNT_仕入伝票_集約参照_合算設定 MNT WITH(NOLOCK)
    ON WK.企業CD = MNT.集約企業CD
   AND WK.店舗CD = MNT.集約店舗CD
 WHERE WK.作成日時 = @CreateDateTime
   AND WK.AspitID  = @AspitId

/* カーソルを開く */
OPEN csrKigyoList
/* レコードデータの読込 */
FETCH NEXT FROM csrKigyoList INTO @KigyoCd
/* 件数分繰り返す */
WHILE @@FETCH_STATUS <> -1
BEGIN
	IF @KigyoCdCsv = ''
		SET @KigyoCdCsv = @KigyoCd
	ELSE
		SET @KigyoCdCsv = @KigyoCdCsv + ',' + @KigyoCd
	/* レコードデータの読込 */
	FETCH NEXT FROM csrKigyoList INTO @KigyoCd
END
/* カーソルを閉じる */
Close csrKigyoList
/* カーソルを削除 */
DEALLOCATE csrKigyoList

/*
SELECT   @CreateDateTime
       , @AspitId       
       , @JyokenDateKbn 
       , @JyokenDate    
       , @JyokenGetsudo 
       , @TargetKbn     

RETURN;
*/

/*
 日付範囲の設定
 */
SET @JyokenDateFrom
    = (SELECT MIN(CASE @JyokenDateKbn
                       WHEN 1 THEN LEFT(@JyokenDate, 10)
                       WHEN 2 THEN LEFT([dbo].[fn_GetGetsudoHanni2](@JyokenGetsudo, M_企業.決算日, M_企業.月度ﾌﾗｸﾞ), 10)
                       WHEN 3 THEN FORMAT(DATEADD(DAY, -6, LEFT([dbo].[fn_GetGetsudoHanni2](@JyokenGetsudo, M_企業.決算日, M_企業.月度ﾌﾗｸﾞ), 10)), 'yyyy/MM/dd')
                   END )
         FROM M_企業 WITH(NOLOCK)
        WHERE EXISTS
              (SELECT *
                 FROM W_バッチ連携抽出条件_選択店舗 WK WITH(NOLOCK)
                WHERE WK.作成日時 = @CreateDateTime
                  AND WK.AspitID  = @AspitId
                  AND WK.企業CD = M_企業.企業CD
              )
      )
SET @JyokenDateTo
    = (SELECT MAX(CASE @JyokenDateKbn
                       WHEN 1 THEN RIGHT(@JyokenDate, 10)
                       WHEN 2 THEN RIGHT([dbo].[fn_GetGetsudoHanni2](@JyokenGetsudo, M_企業.決算日, M_企業.月度ﾌﾗｸﾞ), 10)
                       WHEN 3 THEN FORMAT(DATEADD(DAY, 6, RIGHT([dbo].[fn_GetGetsudoHanni2](@JyokenGetsudo, M_企業.決算日, M_企業.月度ﾌﾗｸﾞ), 10)), 'yyyy/MM/dd')
                   END )
         FROM M_企業 WITH(NOLOCK)
        WHERE EXISTS
              (SELECT *
                 FROM W_バッチ連携抽出条件_選択店舗 WK WITH(NOLOCK)
                WHERE WK.作成日時 = @CreateDateTime
                  AND WK.AspitID  = @AspitId
                  AND WK.企業CD = M_企業.企業CD
              )
      )

/*
 ワーク登録実行（S_仕入伝票HF⇒W_S_仕入伝票HF_集約参照_合算データ）
 */
IF @TargetKbn <> 2
BEGIN
    SET @Query = ''
    SET @Query = @Query + 'INSERT INTO W_S_仕入伝票HF_集約参照_合算データ'
    SET @Query = @Query + '     ( 作成日時'
    SET @Query = @Query + '     , AspitID'
    SET @Query = @Query + '     , 企業CD'
    SET @Query = @Query + '     , 店舗CD'
    SET @Query = @Query + '     , 合算企業CD'
    SET @Query = @Query + '     , 合算店舗CD'
    SET @Query = @Query + '     , 企業伝票番号'
    SET @Query = @Query + '     , 仕入先CD'
    SET @Query = @Query + '     , 科目CD'
    SET @Query = @Query + '     , 精算仕入日'
    SET @Query = @Query + '     , 伝票区分'
    SET @Query = @Query + '     , 支払区分'
    SET @Query = @Query + '     , 店舗伝票合計金額'
    SET @Query = @Query + '     , 店舗伝票外税対象金額'
    SET @Query = @Query + '     , 店舗伝票外税消費税金額'
    SET @Query = @Query + '     , 店舗伝票内税対象金額'
    SET @Query = @Query + '     , 店舗伝票内税消費税金額'
    SET @Query = @Query + '     , 伝票合計金額'
    SET @Query = @Query + '     , 伝票外税対象金額'
    SET @Query = @Query + '     , 伝票外税消費税金額'
    SET @Query = @Query + '     , 伝票内税対象金額'
    SET @Query = @Query + '     , 伝票内税消費税金額'
    SET @Query = @Query + '     , 経費区分'
    SET @Query = @Query + '     , 予算区分'
    SET @Query = @Query + '     , 人件費区分'
    SET @Query = @Query + '     ) '
    SET @Query = @Query + 'SELECT ''' + @CreateDateTime + ''''
    SET @Query = @Query + '     , ''' + @AspitId + ''''
    SET @Query = @Query + '     , SUB_対象店舗情報.企業CD'
    SET @Query = @Query + '     , SUB_対象店舗情報.店舗CD'
    SET @Query = @Query + '     , SUB_対象店舗情報.合算企業CD'
    SET @Query = @Query + '     , SUB_対象店舗情報.合算店舗CD'
    SET @Query = @Query + '     , S_仕入伝票HF.企業伝票番号'
    SET @Query = @Query + '     , S_仕入伝票HF.仕入先CD'
    SET @Query = @Query + '     , S_仕入伝票HF.科目CD'
    SET @Query = @Query + '     , S_仕入伝票HF.精算仕入日'
    SET @Query = @Query + '     , S_仕入伝票HF.伝票区分'
    SET @Query = @Query + '     , S_仕入伝票HF.支払区分'
                                --店舗金額項目⇒常に本部金額表示の場合は本部金額に切り替えてセット
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 1 THEN S_仕入伝票HF.伝票合計金額          ELSE S_仕入伝票HF.店舗伝票合計金額          END'
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 1 THEN S_仕入伝票HF.伝票外税対象金額      ELSE S_仕入伝票HF.店舗伝票外税対象金額      END'
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 1 THEN S_仕入伝票HF.伝票外税消費税金額    ELSE S_仕入伝票HF.店舗伝票外税消費税金額    END'
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 1 THEN S_仕入伝票ｻﾌﾞHF.伝票内税対象金額   ELSE S_仕入伝票ｻﾌﾞHF.店舗伝票内税対象金額   END'
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 1 THEN S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額 ELSE S_仕入伝票ｻﾌﾞHF.店舗伝票内税消費税金額 END'
                                --本部金額項目⇒常に店舗金額表示の場合は店舗金額に切り替えてセット
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 2 THEN S_仕入伝票HF.店舗伝票合計金額          ELSE S_仕入伝票HF.伝票合計金額          END'
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 2 THEN S_仕入伝票HF.店舗伝票外税対象金額      ELSE S_仕入伝票HF.伝票外税対象金額      END'
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 2 THEN S_仕入伝票HF.店舗伝票外税消費税金額    ELSE S_仕入伝票HF.伝票外税消費税金額    END'
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 2 THEN S_仕入伝票ｻﾌﾞHF.店舗伝票内税対象金額   ELSE S_仕入伝票ｻﾌﾞHF.伝票内税対象金額   END'
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 2 THEN S_仕入伝票ｻﾌﾞHF.店舗伝票内税消費税金額 ELSE S_仕入伝票ｻﾌﾞHF.伝票内税消費税金額 END'
                                --科目マスタ値
    SET @Query = @Query + '     , M_科目.経費区分'
    SET @Query = @Query + '     , M_科目.予算区分'
    SET @Query = @Query + '     , M_科目.人件費区分'
    SET @Query = @Query + '  FROM ('
                                   --▼▼▼▼▼ 抽出対象店舗サブクエリ ▼▼▼▼▼
    SET @Query = @Query + '        SELECT W_バッチ連携抽出条件_選択店舗.企業CD'
    SET @Query = @Query + '             , W_バッチ連携抽出条件_選択店舗.店舗CD'
    SET @Query = @Query + '             , W_バッチ連携抽出条件_選択店舗.企業CD AS 合算企業CD'
    SET @Query = @Query + '             , W_バッチ連携抽出条件_選択店舗.店舗CD AS 合算店舗CD'
    SET @Query = @Query + '             , 0 AS 伝票価格区分' --0:伝票と同じ、1:常に本部金額、2:常に店舗金額
    SET @Query = @Query + '          FROM W_バッチ連携抽出条件_選択店舗 WITH(NOLOCK)'
    SET @Query = @Query + '         WHERE W_バッチ連携抽出条件_選択店舗.作成日時 = ''' + @CreateDateTime + ''''
    SET @Query = @Query + '           AND W_バッチ連携抽出条件_選択店舗.AspitID  = ''' + @AspitId + ''''
    SET @Query = @Query + '         UNION '
    SET @Query = @Query + '        SELECT W_バッチ連携抽出条件_選択店舗.企業CD'
    SET @Query = @Query + '             , W_バッチ連携抽出条件_選択店舗.店舗CD'
    SET @Query = @Query + '             , MNT_仕入伝票_集約参照_合算設定.合算企業CD'
    SET @Query = @Query + '             , MNT_仕入伝票_集約参照_合算設定.合算店舗CD'
    SET @Query = @Query + '             , CASE WHEN M_店舗.FC区分 = 1 THEN 2 ELSE 1 END AS 伝票価格区分' --0:伝票と同じ、1:常に本部金額、2:常に店舗金額
    SET @Query = @Query + '          FROM W_バッチ連携抽出条件_選択店舗 WITH(NOLOCK)'
    SET @Query = @Query + '         INNER JOIN'
    SET @Query = @Query + '               MNT_仕入伝票_集約参照_合算設定 WITH(NOLOCK)'
    SET @Query = @Query + '            ON W_バッチ連携抽出条件_選択店舗.企業CD = MNT_仕入伝票_集約参照_合算設定.集約企業CD'
    SET @Query = @Query + '           AND W_バッチ連携抽出条件_選択店舗.店舗CD = MNT_仕入伝票_集約参照_合算設定.集約店舗CD'
    SET @Query = @Query + '         INNER JOIN'
    SET @Query = @Query + '               M_店舗 WITH(NOLOCK)'
    SET @Query = @Query + '            ON M_店舗.企業CD = MNT_仕入伝票_集約参照_合算設定.合算企業CD'
    SET @Query = @Query + '           AND M_店舗.店舗CD = MNT_仕入伝票_集約参照_合算設定.合算店舗CD'
    SET @Query = @Query + '         WHERE W_バッチ連携抽出条件_選択店舗.作成日時 = ''' + @CreateDateTime + ''''
    SET @Query = @Query + '           AND W_バッチ連携抽出条件_選択店舗.AspitID  = ''' + @AspitId + ''''
                                  --▲▲▲▲▲ 抽出対象店舗サブクエリ ▲▲▲▲▲
    SET @Query = @Query + '       ) AS SUB_対象店舗情報'
    SET @Query = @Query + ' INNER JOIN'
    SET @Query = @Query + '       ' + dbo.fn_GetJissekiDataSubQuery('S_仕入伝票HF', @JyokenDateFrom, @JyokenDateTo, @KigyoCdCsv, '', '')
    SET @Query = @Query + '    ON S_仕入伝票HF.企業CD = SUB_対象店舗情報.合算企業CD'
    SET @Query = @Query + '   AND S_仕入伝票HF.店舗CD = SUB_対象店舗情報.合算店舗CD'
    SET @Query = @Query + '   AND S_仕入伝票HF.精算仕入日 >= ''' + @JyokenDateFrom + ''''
    SET @Query = @Query + '   AND S_仕入伝票HF.精算仕入日 <= ''' + @JyokenDateTo + ''''
    SET @Query = @Query + '  LEFT JOIN'
    SET @Query = @Query + '       ' + dbo.fn_GetJissekiDataSubQuery('S_仕入伝票ｻﾌﾞHF', @JyokenDateFrom, @JyokenDateTo, @KigyoCdCsv, '', '')
    SET @Query = @Query + '    ON S_仕入伝票ｻﾌﾞHF.企業CD = S_仕入伝票HF.企業CD'
    SET @Query = @Query + '   AND S_仕入伝票ｻﾌﾞHF.企業伝票番号 = S_仕入伝票HF.企業伝票番号'
    SET @Query = @Query + '  LEFT JOIN'
    SET @Query = @Query + '       M_科目 WITH(NOLOCK)'
    SET @Query = @Query + '    ON M_科目.企業CD = S_仕入伝票HF.企業CD'
    SET @Query = @Query + '   AND M_科目.科目CD = S_仕入伝票HF.科目CD'
                            --キー重複回避
    SET @Query = @Query + ' WHERE NOT EXISTS'
    SET @Query = @Query + '       (SELECT *'
    SET @Query = @Query + '          FROM W_S_仕入伝票HF_集約参照_合算データ AS Target'
    SET @Query = @Query + '         WHERE Target.作成日時     = ''' + @CreateDateTime + ''''
    SET @Query = @Query + '           AND Target.AspitID      = ''' + @AspitId + ''''
    SET @Query = @Query + '           AND Target.企業CD       = SUB_対象店舗情報.企業CD'
    SET @Query = @Query + '           AND Target.店舗CD       = SUB_対象店舗情報.店舗CD'
    SET @Query = @Query + '           AND Target.合算企業CD   = SUB_対象店舗情報.合算企業CD'
    SET @Query = @Query + '           AND Target.合算店舗CD   = SUB_対象店舗情報.合算店舗CD'
    SET @Query = @Query + '           AND Target.企業伝票番号 = S_仕入伝票HF.企業伝票番号'
    SET @Query = @Query + '       )'
    -- SQL実行
    EXEC(@Query)
    --エラーの場合、エラーコードを返却
    IF @@error <> 0 RETURN @@error
    
END


/*
 ワーク登録実行（S_仕入日次実績F⇒W_S_仕入日次実績F_集約参照_合算データ）
 */
IF @TargetKbn <> 1
BEGIN
    SET @Query = ''
    SET @Query = @Query + 'INSERT INTO W_S_仕入日次実績F_集約参照_合算データ'
    SET @Query = @Query + '     ( 作成日時'
    SET @Query = @Query + '     , AspitID'
    SET @Query = @Query + '     , 企業CD'
    SET @Query = @Query + '     , 店舗CD'
    SET @Query = @Query + '     , 合算企業CD'
    SET @Query = @Query + '     , 合算店舗CD'
    SET @Query = @Query + '     , 合算部門CD'
    SET @Query = @Query + '     , 仕入日'
    SET @Query = @Query + '     , 仕入先CD'
    SET @Query = @Query + '     , 企業食材CD'
    SET @Query = @Query + '     , 科目CD'
    SET @Query = @Query + '     , 仕入実績数量'
    SET @Query = @Query + '     , 店舗仕入実績金額'
    SET @Query = @Query + '     , 税抜店舗仕入実績金額'
    SET @Query = @Query + '     , 店舗最低単価'
    SET @Query = @Query + '     , 店舗最高単価'
    SET @Query = @Query + '     , 仕入実績金額'
    SET @Query = @Query + '     , 税抜仕入実績金額'
    SET @Query = @Query + '     , 最低単価'
    SET @Query = @Query + '     , 最高単価'
    SET @Query = @Query + '     , 経費区分'
    SET @Query = @Query + '     , 予算区分'
    SET @Query = @Query + '     , 人件費区分'
    SET @Query = @Query + '     ) '
    SET @Query = @Query + 'SELECT ''' + @CreateDateTime + ''''
    SET @Query = @Query + '     , ''' + @AspitId + ''''
    SET @Query = @Query + '     , SUB_対象店舗情報.企業CD'
    SET @Query = @Query + '     , SUB_対象店舗情報.店舗CD'
    SET @Query = @Query + '     , SUB_対象店舗情報.合算企業CD'
    SET @Query = @Query + '     , SUB_対象店舗情報.合算店舗CD'
    SET @Query = @Query + '     , S_仕入日次実績F.部門CD'
    SET @Query = @Query + '     , S_仕入日次実績F.仕入日'
    SET @Query = @Query + '     , S_仕入日次実績F.仕入先CD'
    SET @Query = @Query + '     , S_仕入日次実績F.企業食材CD'
    SET @Query = @Query + '     , S_仕入日次実績F.科目CD'
    SET @Query = @Query + '     , S_仕入日次実績F.仕入実績数量'
                                --店舗金額項目⇒常に本部金額表示の場合は本部金額に切り替えてセット
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 1 THEN S_仕入日次実績F.仕入実績金額     ELSE S_仕入日次実績F.店舗仕入実績金額     END'
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 1 THEN S_仕入日次実績F.税抜仕入実績金額 ELSE S_仕入日次実績F.税抜店舗仕入実績金額 END'
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 1 THEN S_仕入日次実績F.最低単価         ELSE S_仕入日次実績F.店舗最低単価         END'
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 1 THEN S_仕入日次実績F.最高単価         ELSE S_仕入日次実績F.店舗最高単価         END'
                                --本部金額項目⇒常に店舗金額表示の場合は店舗金額に切り替えてセット
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 2 THEN S_仕入日次実績F.店舗仕入実績金額     ELSE S_仕入日次実績F.仕入実績金額     END'
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 2 THEN S_仕入日次実績F.税抜店舗仕入実績金額 ELSE S_仕入日次実績F.税抜仕入実績金額 END'
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 2 THEN S_仕入日次実績F.店舗最低単価         ELSE S_仕入日次実績F.最低単価         END'
    SET @Query = @Query + '     , CASE WHEN 伝票価格区分 = 2 THEN S_仕入日次実績F.店舗最高単価         ELSE S_仕入日次実績F.最高単価         END'
                                --科目マスタ値
    SET @Query = @Query + '     , M_科目.経費区分'
    SET @Query = @Query + '     , M_科目.予算区分'
    SET @Query = @Query + '     , M_科目.人件費区分'
    SET @Query = @Query + '  FROM ('
                                   --▼▼▼▼▼ 抽出対象店舗サブクエリ ▼▼▼▼▼
    SET @Query = @Query + '        SELECT W_バッチ連携抽出条件_選択店舗.企業CD'
    SET @Query = @Query + '             , W_バッチ連携抽出条件_選択店舗.店舗CD'
    SET @Query = @Query + '             , W_バッチ連携抽出条件_選択店舗.企業CD AS 合算企業CD'
    SET @Query = @Query + '             , W_バッチ連携抽出条件_選択店舗.店舗CD AS 合算店舗CD'
    SET @Query = @Query + '             , 0 AS 伝票価格区分' --0:伝票と同じ、1:常に本部金額、2:常に店舗金額
    SET @Query = @Query + '          FROM W_バッチ連携抽出条件_選択店舗 WITH(NOLOCK)'
    SET @Query = @Query + '         WHERE W_バッチ連携抽出条件_選択店舗.作成日時 = ''' + @CreateDateTime + ''''
    SET @Query = @Query + '           AND W_バッチ連携抽出条件_選択店舗.AspitID  = ''' + @AspitId + ''''
    SET @Query = @Query + '         UNION '
    SET @Query = @Query + '        SELECT W_バッチ連携抽出条件_選択店舗.企業CD'
    SET @Query = @Query + '             , W_バッチ連携抽出条件_選択店舗.店舗CD'
    SET @Query = @Query + '             , MNT_仕入伝票_集約参照_合算設定.合算企業CD'
    SET @Query = @Query + '             , MNT_仕入伝票_集約参照_合算設定.合算店舗CD'
    SET @Query = @Query + '             , CASE WHEN M_店舗.FC区分 = 1 THEN 2 ELSE 1 END AS 伝票価格区分' --0:伝票と同じ、1:常に本部金額、2:常に店舗金額
    SET @Query = @Query + '          FROM W_バッチ連携抽出条件_選択店舗 WITH(NOLOCK)'
    SET @Query = @Query + '         INNER JOIN'
    SET @Query = @Query + '               MNT_仕入伝票_集約参照_合算設定 WITH(NOLOCK)'
    SET @Query = @Query + '            ON W_バッチ連携抽出条件_選択店舗.企業CD = MNT_仕入伝票_集約参照_合算設定.集約企業CD'
    SET @Query = @Query + '           AND W_バッチ連携抽出条件_選択店舗.店舗CD = MNT_仕入伝票_集約参照_合算設定.集約店舗CD'
    SET @Query = @Query + '         INNER JOIN'
    SET @Query = @Query + '               M_店舗 WITH(NOLOCK)'
    SET @Query = @Query + '            ON M_店舗.企業CD = MNT_仕入伝票_集約参照_合算設定.合算企業CD'
    SET @Query = @Query + '           AND M_店舗.店舗CD = MNT_仕入伝票_集約参照_合算設定.合算店舗CD'
    SET @Query = @Query + '         WHERE W_バッチ連携抽出条件_選択店舗.作成日時 = ''' + @CreateDateTime + ''''
    SET @Query = @Query + '           AND W_バッチ連携抽出条件_選択店舗.AspitID  = ''' + @AspitId + ''''
                                   --▲▲▲▲▲ 抽出対象店舗サブクエリ ▲▲▲▲▲
    SET @Query = @Query + '       ) AS SUB_対象店舗情報'
    SET @Query = @Query + ' INNER JOIN'
    SET @Query = @Query + '       ' + dbo.fn_GetJissekiDataSubQuery('S_仕入日次実績F',@JyokenDateFrom, @JyokenDateTo, @KigyoCdCsv, '', '')
    SET @Query = @Query + '    ON S_仕入日次実績F.企業CD = SUB_対象店舗情報.合算企業CD'
    SET @Query = @Query + '   AND S_仕入日次実績F.店舗CD = SUB_対象店舗情報.合算店舗CD'
    SET @Query = @Query + '   AND S_仕入日次実績F.仕入日 >= ''' + @JyokenDateFrom + ''''
    SET @Query = @Query + '   AND S_仕入日次実績F.仕入日 <= ''' + @JyokenDateTo + ''''
    SET @Query = @Query + '  LEFT JOIN'
    SET @Query = @Query + '       M_科目 WITH(NOLOCK)'
    SET @Query = @Query + '    ON M_科目.企業CD = S_仕入日次実績F.企業CD'
    SET @Query = @Query + '   AND M_科目.科目CD = S_仕入日次実績F.科目CD'
                            --キー重複回避
    SET @Query = @Query + ' WHERE NOT EXISTS'
    SET @Query = @Query + '       (SELECT *'
    SET @Query = @Query + '          FROM W_S_仕入日次実績F_集約参照_合算データ AS Target'
    SET @Query = @Query + '         WHERE Target.作成日時     = ''' + @CreateDateTime + ''''
    SET @Query = @Query + '           AND Target.AspitID      = ''' + @AspitId + ''''
    SET @Query = @Query + '           AND Target.企業CD       = SUB_対象店舗情報.企業CD'
    SET @Query = @Query + '           AND Target.店舗CD       = SUB_対象店舗情報.店舗CD'
    SET @Query = @Query + '           AND Target.合算企業CD   = SUB_対象店舗情報.合算企業CD'
    SET @Query = @Query + '           AND Target.合算店舗CD   = SUB_対象店舗情報.合算店舗CD'
    SET @Query = @Query + '           AND Target.合算部門CD   = S_仕入日次実績F.部門CD'
    SET @Query = @Query + '           AND Target.仕入日       = S_仕入日次実績F.仕入日'
    SET @Query = @Query + '           AND Target.仕入先CD     = S_仕入日次実績F.仕入先CD'
    SET @Query = @Query + '           AND Target.企業食材CD   = S_仕入日次実績F.企業食材CD'
    SET @Query = @Query + '           AND Target.科目CD       = S_仕入日次実績F.科目CD'
    SET @Query = @Query + '       )'
    -- SQL実行
    EXEC(@Query)
    --エラーの場合、エラーコードを返却
    IF @@error <> 0 RETURN @@error
END


--正常終了
RETURN 0;

SET QUOTED_IDENTIFIER OFF 
GO

SET ANSI_NULLS ON 	
GO

