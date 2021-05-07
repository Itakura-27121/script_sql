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

/*
 ワーク登録実行（S_仕入伝票HF⇒W_S_仕入伝票HF_集約参照_合算データ）
 */
IF @TargetKbn <> 2
BEGIN
    INSERT INTO W_S_仕入伝票HF_集約参照_合算データ
         ( 作成日時
         , AspitID
         , 企業CD
         , 店舗CD
         , 合算企業CD
         , 合算店舗CD
         , 企業伝票番号
         , 科目CD
         , 精算仕入日
         , 伝票区分
         , 支払区分
         , 経費区分
         , 予算区分
         , 人件費区分
         , 店舗伝票合計金額
         , 店舗伝票外税消費税金額
         , 伝票合計金額
         , 伝票外税消費税金額
         ) 
    SELECT @CreateDateTime
         , @AspitId
         , SUB_対象店舗情報.企業CD
         , SUB_対象店舗情報.店舗CD
         , SUB_対象店舗情報.合算企業CD
         , SUB_対象店舗情報.合算店舗CD
         , S_仕入伝票HF.企業伝票番号
         , S_仕入伝票HF.科目CD
         , S_仕入伝票HF.精算仕入日
         , S_仕入伝票HF.伝票区分
         , S_仕入伝票HF.支払区分
         , M_科目.経費区分
         , M_科目.予算区分
         , M_科目.人件費区分
         --店舗金額項目⇒常に本部金額表示の場合は本部金額に切り替えてセット
         , CASE WHEN 伝票価格区分 = 1
                THEN S_仕入伝票HF.伝票合計金額
                ELSE S_仕入伝票HF.店舗伝票合計金額
            END 
         , CASE WHEN 伝票価格区分 = 1
                THEN S_仕入伝票HF.伝票外税消費税金額
                ELSE S_仕入伝票HF.店舗伝票外税消費税金額
            END 
         --本部金額項目⇒常に店舗金額表示の場合は店舗金額に切り替えてセット
         , CASE WHEN 伝票価格区分 = 2
                THEN S_仕入伝票HF.店舗伝票合計金額
                ELSE S_仕入伝票HF.伝票合計金額
            END 
         , CASE WHEN 伝票価格区分 = 2
                THEN S_仕入伝票HF.店舗伝票外税消費税金額
                ELSE S_仕入伝票HF.伝票外税消費税金額
            END 
      FROM (--▼▼▼▼▼ 抽出対象店舗サブクエリ ▼▼▼▼▼
            SELECT SUB_店舗リスト.*
                 , CASE @JyokenDateKbn
                        WHEN 1 THEN LEFT(@JyokenDate, 10)
                        WHEN 2 THEN LEFT([dbo].[fn_GetGetsudoHanni2](@JyokenGetsudo, M_企業.締日, M_企業.月度ﾌﾗｸﾞ), 10)
                        WHEN 3 THEN FORMAT(DATEADD(DAY, -6, LEFT([dbo].[fn_GetGetsudoHanni2](@JyokenGetsudo, M_企業.締日, M_企業.月度ﾌﾗｸﾞ), 10)), 'yyyy/MM/dd')
                    END AS 日付From
                 , CASE @JyokenDateKbn
                        WHEN 1 THEN RIGHT(@JyokenDate, 10)
                        WHEN 2 THEN RIGHT([dbo].[fn_GetGetsudoHanni2](@JyokenGetsudo, M_企業.締日, M_企業.月度ﾌﾗｸﾞ), 10)
                        WHEN 3 THEN FORMAT(DATEADD(DAY, 6, RIGHT([dbo].[fn_GetGetsudoHanni2](@JyokenGetsudo, M_企業.締日, M_企業.月度ﾌﾗｸﾞ), 10)), 'yyyy/MM/dd')
                    END AS 日付To
              FROM (SELECT W_バッチ連携抽出条件_選択店舗.企業CD
                         , W_バッチ連携抽出条件_選択店舗.店舗CD
                         , W_バッチ連携抽出条件_選択店舗.企業CD AS 合算企業CD
                         , W_バッチ連携抽出条件_選択店舗.店舗CD AS 合算店舗CD
                         , 0 AS 伝票価格区分 --0:伝票と同じ、1:常に本部金額、2:常に店舗金額
                      FROM W_バッチ連携抽出条件_選択店舗
                     WHERE W_バッチ連携抽出条件_選択店舗.作成日時 = @CreateDateTime
                       AND W_バッチ連携抽出条件_選択店舗.AspitID  = @AspitId
                     UNION 
                    SELECT W_バッチ連携抽出条件_選択店舗.企業CD
                         , W_バッチ連携抽出条件_選択店舗.店舗CD
                         , MNT_仕入伝票_集約参照_合算設定.合算企業CD
                         , MNT_仕入伝票_集約参照_合算設定.合算店舗CD
                         , CASE WHEN M_店舗.FC区分 = 1 THEN 2 ELSE 1 END AS 伝票価格区分 --0:伝票と同じ、1:常に本部金額、2:常に店舗金額
                      FROM W_バッチ連携抽出条件_選択店舗
                     INNER JOIN
                           MNT_仕入伝票_集約参照_合算設定 WITH(NOLOCK)
                        ON W_バッチ連携抽出条件_選択店舗.企業CD = MNT_仕入伝票_集約参照_合算設定.集約企業CD
                       AND W_バッチ連携抽出条件_選択店舗.店舗CD = MNT_仕入伝票_集約参照_合算設定.集約店舗CD
                     INNER JOIN
                           M_店舗 WITH(NOLOCK)
                        ON M_店舗.企業CD = MNT_仕入伝票_集約参照_合算設定.合算企業CD
                       AND M_店舗.店舗CD = MNT_仕入伝票_集約参照_合算設定.合算店舗CD
                     WHERE W_バッチ連携抽出条件_選択店舗.作成日時 = @CreateDateTime
                       AND W_バッチ連携抽出条件_選択店舗.AspitID  = @AspitId
                   ) SUB_店舗リスト
             INNER JOIN
                   M_企業 WITH(NOLOCK)
                ON M_企業.企業CD = SUB_店舗リスト.企業CD
            --▲▲▲▲▲ 抽出対象店舗サブクエリ ▲▲▲▲▲
           ) AS SUB_対象店舗情報
     INNER JOIN
           S_仕入伝票HF WITH(NOLOCK)
        ON S_仕入伝票HF.企業CD = SUB_対象店舗情報.合算企業CD
       AND S_仕入伝票HF.店舗CD = SUB_対象店舗情報.合算店舗CD
       AND S_仕入伝票HF.精算仕入日 >= SUB_対象店舗情報.日付From
       AND S_仕入伝票HF.精算仕入日 <= SUB_対象店舗情報.日付To
      LEFT JOIN
           M_科目 WITH(NOLOCK)
        ON M_科目.企業CD = S_仕入伝票HF.企業CD
       AND M_科目.科目CD = S_仕入伝票HF.科目CD

    --エラーの場合、エラーコードを返却
    IF @@error <> 0 RETURN @@error
END


/*
 ワーク登録実行（S_仕入日次実績F⇒W_S_仕入日次実績F_集約参照_合算データ）
 */
IF @TargetKbn <> 1
BEGIN
    INSERT INTO W_S_仕入日次実績F_集約参照_合算データ
         ( 作成日時
         , AspitID
         , 企業CD
         , 店舗CD
         , 合算企業CD
         , 合算店舗CD
         , 仕入日
         , 仕入先CD
         , 企業食材CD
         , 仕入実績数量
         , 店舗仕入実績金額
         , 税抜店舗仕入実績金額
         , 仕入実績金額
         , 税抜仕入実績金額
         ) 
    SELECT @CreateDateTime
         , @AspitId
         , SUB_対象店舗情報.企業CD
         , SUB_対象店舗情報.店舗CD
         , SUB_対象店舗情報.合算企業CD
         , SUB_対象店舗情報.合算店舗CD
         , S_仕入日次実績F.仕入日
         , S_仕入日次実績F.仕入先CD
         , S_仕入日次実績F.企業食材CD
         , SUM(S_仕入日次実績F.仕入実績数量)
         --店舗金額項目⇒常に本部金額表示の場合は本部金額に切り替えてセット
         , SUM(CASE WHEN 伝票価格区分 = 1
                    THEN S_仕入日次実績F.仕入実績金額
                    ELSE S_仕入日次実績F.店舗仕入実績金額
                END )
         , SUM(CASE WHEN 伝票価格区分 = 1
                    THEN S_仕入日次実績F.税抜仕入実績金額
                    ELSE S_仕入日次実績F.税抜店舗仕入実績金額
                END )
         --本部金額項目⇒常に店舗金額表示の場合は店舗金額に切り替えてセット
         , SUM(CASE WHEN 伝票価格区分 = 2
                    THEN S_仕入日次実績F.店舗仕入実績金額
                    ELSE S_仕入日次実績F.仕入実績金額
                END )
         , SUM(CASE WHEN 伝票価格区分 = 2
                    THEN S_仕入日次実績F.税抜店舗仕入実績金額
                    ELSE S_仕入日次実績F.税抜仕入実績金額
                END )
      FROM (--▼▼▼▼▼ 抽出対象店舗サブクエリ ▼▼▼▼▼
            SELECT SUB_店舗リスト.*
                 , CASE @JyokenDateKbn
                        WHEN 1 THEN LEFT(@JyokenDate, 10)
                        WHEN 2 THEN LEFT([dbo].[fn_GetGetsudoHanni2](@JyokenGetsudo, M_企業.締日, M_企業.月度ﾌﾗｸﾞ), 10)
                        WHEN 3 THEN FORMAT(DATEADD(DAY, -6, LEFT([dbo].[fn_GetGetsudoHanni2](@JyokenGetsudo, M_企業.締日, M_企業.月度ﾌﾗｸﾞ), 10)), 'yyyy/MM/dd')
                    END AS 日付From
                 , CASE @JyokenDateKbn
                        WHEN 1 THEN RIGHT(@JyokenDate, 10)
                        WHEN 2 THEN RIGHT([dbo].[fn_GetGetsudoHanni2](@JyokenGetsudo, M_企業.締日, M_企業.月度ﾌﾗｸﾞ), 10)
                        WHEN 3 THEN FORMAT(DATEADD(DAY, 6, RIGHT([dbo].[fn_GetGetsudoHanni2](@JyokenGetsudo, M_企業.締日, M_企業.月度ﾌﾗｸﾞ), 10)), 'yyyy/MM/dd')
                    END AS 日付To
              FROM (SELECT W_バッチ連携抽出条件_選択店舗.企業CD
                         , W_バッチ連携抽出条件_選択店舗.店舗CD
                         , W_バッチ連携抽出条件_選択店舗.企業CD AS 合算企業CD
                         , W_バッチ連携抽出条件_選択店舗.店舗CD AS 合算店舗CD
                         , 0 AS 伝票価格区分 --0:伝票と同じ、1:常に本部金額、2:常に店舗金額
                      FROM W_バッチ連携抽出条件_選択店舗
                     WHERE W_バッチ連携抽出条件_選択店舗.作成日時 = @CreateDateTime
                       AND W_バッチ連携抽出条件_選択店舗.AspitID  = @AspitId
                     UNION 
                    SELECT W_バッチ連携抽出条件_選択店舗.企業CD
                         , W_バッチ連携抽出条件_選択店舗.店舗CD
                         , MNT_仕入伝票_集約参照_合算設定.合算企業CD
                         , MNT_仕入伝票_集約参照_合算設定.合算店舗CD
                         , CASE WHEN M_店舗.FC区分 = 1 THEN 2 ELSE 1 END AS 伝票価格区分 --0:伝票と同じ、1:常に本部金額、2:常に店舗金額
                      FROM W_バッチ連携抽出条件_選択店舗
                     INNER JOIN
                           MNT_仕入伝票_集約参照_合算設定 WITH(NOLOCK)
                        ON W_バッチ連携抽出条件_選択店舗.企業CD = MNT_仕入伝票_集約参照_合算設定.集約企業CD
                       AND W_バッチ連携抽出条件_選択店舗.店舗CD = MNT_仕入伝票_集約参照_合算設定.集約店舗CD
                     INNER JOIN
                           M_店舗 WITH(NOLOCK)
                        ON M_店舗.企業CD = MNT_仕入伝票_集約参照_合算設定.合算企業CD
                       AND M_店舗.店舗CD = MNT_仕入伝票_集約参照_合算設定.合算店舗CD
                     WHERE W_バッチ連携抽出条件_選択店舗.作成日時 = @CreateDateTime
                       AND W_バッチ連携抽出条件_選択店舗.AspitID  = @AspitId
                   ) SUB_店舗リスト
             INNER JOIN
                   M_企業 WITH(NOLOCK)
                ON M_企業.企業CD = SUB_店舗リスト.企業CD
            --▲▲▲▲▲ 抽出対象店舗サブクエリ ▲▲▲▲▲
           ) AS SUB_対象店舗情報
     INNER JOIN
           S_仕入日次実績F WITH(NOLOCK)
        ON S_仕入日次実績F.企業CD = SUB_対象店舗情報.合算企業CD
       AND S_仕入日次実績F.店舗CD = SUB_対象店舗情報.合算店舗CD
       AND S_仕入日次実績F.仕入日 >= SUB_対象店舗情報.日付From
       AND S_仕入日次実績F.仕入日 <= SUB_対象店舗情報.日付To
     GROUP BY
           SUB_対象店舗情報.企業CD
         , SUB_対象店舗情報.店舗CD
         , SUB_対象店舗情報.合算企業CD
         , SUB_対象店舗情報.合算店舗CD
         , S_仕入日次実績F.仕入日
         , S_仕入日次実績F.仕入先CD
         , S_仕入日次実績F.企業食材CD

    --エラーの場合、エラーコードを返却
    IF @@error <> 0 RETURN @@error
END


--正常終了
RETURN 0;

SET QUOTED_IDENTIFIER OFF 
GO

SET ANSI_NULLS ON 	
GO

