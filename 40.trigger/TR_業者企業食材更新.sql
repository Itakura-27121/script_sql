SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP TRIGGER TR_業者企業食材更新
GO


CREATE TRIGGER TR_業者企業食材更新
ON M_業者企業食材
FOR UPDATE,DELETE,INSERT
AS
/************************************************************************
 *  オブジェクト: TR_業者企業食材更新
 *  機能概要    : [M_業者企業食材]変更時の履歴保持対応
 *  備考        : ★注意★
 *              : このトリガーの処理の都合上、[M_業者企業食材]のSQLによる更新は1件ずつ行うこと
 *              : 
 *              : 以下を実施
 *              : ・[M_履歴_業者企業食材]へのINSERT
 *              : ・[TMP_食材_売価]のDELETE-INSERT(中間テーブルに影響があった場合)
 *              : ・[TMP_食材_仕入先配送パターン]のDELETE-INSERT(中間テーブルに影響があった場合)
 *  更新履歴    : Rev 7.4.16   新規作成 by oisi
 *              : Rev 14.1.16  項目『確認ﾕｰｻﾞID』『確認日付』『小数発注』『業者小数発注』『備考』『業者備考』追加 by 吉村
 *              : Rev 17.9.19  No.17_052 食材マスタの中間テーブル構築(s-768) by 吉村み
 *              : Rev 19.1.25  No.18_041 食材マスタ関連機能改修(s-715,s-756,s-798,s-797,s-802,s-847,s-859,s-873) 以下の項目を追加 by 吉村
 *              :              [温度帯],[不定貫対象区分],[伝票明細入力対象区分],[消費税率区分],[新消費税区分開始日]
 *              :              ,[業者新消費税区分開始日],[新消費税区分],[業者新消費税区分],[食材承認ﾙｰﾄCD],[添付ﾌｧｲﾙID1],[添付ﾌｧｲﾙID2],[添付ﾌｧｲﾙID3]
 *              :              ,[最終更新ﾕｰｻﾞID],[最終更新日付],[最終更新利用者区分],[最終更新ｽﾃｰﾀｽ],[削除予定日付],[追加配送パターン]
 *              : Rev 21.12.17 No.316 【保守対応】伝票起票時に正しい金額が反映されない(help-7321) by 松尾
 ************************************************************************/
    DECLARE @ShokuzaiID         int             -- 食材ID（新）
    DECLARE @delShokuzaiID      int             -- 食材ID（旧）
    DECLARE @UpdateFlg          int             -- 更新ﾌﾗｸﾞ(中間テーブルに影響がある項目が更新されたか判断するﾌﾗｸﾞ)
    DECLARE @patternName        varchar(20)     -- 配送パターン名称
    DECLARE @patternNameList    varchar(100)    -- 配送パターン名称の"、"区切り文字列
    
    -- 【保守調査用ここから】
    IF (SELECT 企業CD FROM INSERTED) = 28620738 OR (SELECT 企業CD FROM DELETED) = 28620738
    BEGIN
	    DECLARE @varSysDate    varchar(19)
		SET @varSysDate = REPLACE(CONVERT(varchar, GETDATE(), 120), '-', '/')

        INSERT INTO 調査用_業者企業食材
        SELECT 'INSERTED' AS データ区分
              ,@varSysDate AS 処理日時
              ,INSERTED.*
          FROM INSERTED
        
        INSERT INTO 調査用_業者企業食材
        SELECT 'DELETED' AS データ区分
              ,@varSysDate AS 処理日時
              ,DELETED.*
          FROM DELETED
    END
    -- 【保守調査用ここまで】
    
	--承認済みの食材を変更した場合のみ、前回食材承認ルートCDを更新する
	IF (SELECT 企業反映日付 FROM DELETED) >= (SELECT ISNULL(修正日付,登録日付) FROM DELETED)
	BEGIN
		UPDATE [M_業者企業食材] SET
			[前回食材承認ﾙｰﾄCD] = DELETED.[食材承認ﾙｰﾄCD]
			FROM DELETED
			WHERE [M_業者企業食材].[食材ID] = DELETED.[食材ID]
	END

    IF (SELECT CASE [最終更新ｽﾃｰﾀｽ] WHEN 1 THEN 'SKIP' WHEN 3 THEN 'SKIP' ELSE '' END FROM DELETED) = 'SKIP'
    BEGIN
        --DELETED.[最終更新ｽﾃｰﾀｽ]＝1(1次承認済み) or 3(差し戻し) の場合は履歴を作成しない
        GOTO TEMPORARY_UPDATE
    END
    
    
    SET @ShokuzaiID = NULL
    SET @delShokuzaiID = NULL
    SET @UpdateFlg = NULL
    
    SELECT @ShokuzaiID = 食材ID FROM INSERTED
    SELECT @delShokuzaiID = 食材ID FROM DELETED
    
    DECLARE PATTERN_NAME_CURSOR CURSOR FOR
        SELECT
            ISNULL([M_仕入先配送ﾊﾟﾀｰﾝ].[配送ﾊﾟﾀｰﾝ名称], '(' + CONVERT(VARCHAR, [M_仕入先追加配送ﾊﾟﾀｰﾝ].[配送ﾊﾟﾀｰﾝCD]) + ')') AS 名称
        FROM
            [M_仕入先追加配送ﾊﾟﾀｰﾝ]
        LEFT JOIN
             [M_仕入先配送ﾊﾟﾀｰﾝ] WITH(NOLOCK)
          ON [M_仕入先配送ﾊﾟﾀｰﾝ].[企業CD] = [M_仕入先追加配送ﾊﾟﾀｰﾝ].[企業CD]
         AND [M_仕入先配送ﾊﾟﾀｰﾝ].[仕入先CD] = [M_仕入先追加配送ﾊﾟﾀｰﾝ].[仕入先CD]
         AND [M_仕入先配送ﾊﾟﾀｰﾝ].[配送ﾊﾟﾀｰﾝCD] = [M_仕入先追加配送ﾊﾟﾀｰﾝ].[配送ﾊﾟﾀｰﾝCD]
        WHERE [M_仕入先追加配送ﾊﾟﾀｰﾝ].[食材ID] = @delShokuzaiID
        ORDER BY
            [M_仕入先追加配送ﾊﾟﾀｰﾝ].[配送ﾊﾟﾀｰﾝCD]
    
    -- 配送パターン名称リストの事前取得
    SET @patternNameList = ''
    OPEN PATTERN_NAME_CURSOR
        FETCH NEXT FROM PATTERN_NAME_CURSOR INTO @patternName
        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF @patternNameList = ''
                SET @patternNameList = @patternName
            ELSE
                SET @patternNameList = @patternNameList + '、' + @patternName
            FETCH NEXT FROM PATTERN_NAME_CURSOR INTO @patternName
        END
    CLOSE PATTERN_NAME_CURSOR
    DEALLOCATE PATTERN_NAME_CURSOR
    
    
    /* DELETEDテーブルからデータ取得 */
    INSERT INTO [M_履歴_業者企業食材]
    (
         [食材ID]
        ,[業者CD]
        ,[業者食材CD]
        ,[企業CD]
        ,[企業食材CD]
        ,[業者食材名称]
        ,[業者食材ｶﾅ名称]
        ,[企業食材名称]
        ,[企業食材ｶﾅ名称]
        ,[規格]
        ,[規格ｶﾅ名称]
        ,[大分類CD]
        ,[中分類CD]
        ,[取扱開始日]
        ,[取扱終了日]
        ,[業者新単価開始日]
        ,[業者本部旧売価]
        ,[業者本部新売価]
        ,[業者店舗旧売価]
        ,[業者店舗新売価]
        ,[業者前回新単価開始日]
        ,[業者前回本部旧売価]
        ,[業者前回本部新売価]
        ,[業者前回店舗旧売価]
        ,[業者前回店舗新売価]
        ,[業者店舗旧単価適用区分]
        ,[業者店舗新単価適用区分]
        ,[新単価開始日]
        ,[本部旧売価]
        ,[本部新売価]
        ,[店舗旧売価]
        ,[店舗新売価]
        ,[店舗旧単価適用区分]
        ,[店舗新単価適用区分]
        ,[前回新単価開始日]
        ,[前回本部旧売価]
        ,[前回本部新売価]
        ,[前回店舗旧売価]
        ,[前回店舗新売価]
        ,[単価単位]
        ,[発注入数]
        ,[発注単位]
        ,[消費税区分]
        ,[発注区分]
        ,[物流区分]
        ,[新二次店開始日]
        ,[二次店仕入先CD]
        ,[新二次店仕入先CD]
        ,[業者単価単位]
        ,[業者発注入数]
        ,[業者発注単位]
        ,[業者消費税区分]
        ,[業者発注区分]
        ,[業者物流区分]
        ,[業者新二次店開始日]
        ,[業者二次店仕入先CD]
        ,[業者新二次店仕入先CD]
        ,[諸口区分]
        ,[業者相場品区分]
        ,[相場品区分]
        ,[配送ﾊﾟﾀｰﾝCD]
        ,[商品情報管理区分]
        ,[登録ﾕｰｻﾞID]
        ,[登録日付]
        ,[修正ﾕｰｻﾞID]
        ,[修正日付]
        ,[企業反映ﾕｰｻﾞID]
        ,[企業反映日付]
        ,[企業更新ﾌﾗｸﾞ]
        ,[業者取扱開始日]
        ,[業者取扱終了日]
        ,[SESSIONID]
        ,[新規作成日時]
        ,[確認ﾕｰｻﾞID]
        ,[確認日付]
        ,[小数発注]
        ,[業者小数発注]
        ,[備考]
        ,[業者備考]
        ,[温度帯]
        ,[不定貫対象区分]
        ,[伝票明細入力対象区分]
        ,[消費税率区分]
        ,[新消費税区分開始日]
        ,[業者新消費税区分開始日]
        ,[新消費税区分]
        ,[業者新消費税区分]
        ,[食材承認ﾙｰﾄCD]
        ,[添付ﾌｧｲﾙID1]
        ,[添付ﾌｧｲﾙID2]
        ,[添付ﾌｧｲﾙID3]
        ,[最終更新ﾕｰｻﾞID]
        ,[最終更新日付]
        ,[最終更新利用者区分]
        ,[最終更新ｽﾃｰﾀｽ]
        ,[削除予定日付]
        ,[追加配送パターン]
    )
    SELECT
         [食材ID]
        ,[業者CD]
        ,[業者食材CD]
        ,[企業CD]
        ,[企業食材CD]
        ,[業者食材名称]
        ,[業者食材ｶﾅ名称]
        ,[企業食材名称]
        ,[企業食材ｶﾅ名称]
        ,[規格]
        ,[規格ｶﾅ名称]
        ,[大分類CD]
        ,[中分類CD]
        ,[取扱開始日]
        ,[取扱終了日]
        ,[業者新単価開始日]
        ,[業者本部旧売価]
        ,[業者本部新売価]
        ,[業者店舗旧売価]
        ,[業者店舗新売価]
        ,[業者前回新単価開始日]
        ,[業者前回本部旧売価]
        ,[業者前回本部新売価]
        ,[業者前回店舗旧売価]
        ,[業者前回店舗新売価]
        ,[業者店舗旧単価適用区分]
        ,[業者店舗新単価適用区分]
        ,[新単価開始日]
        ,[本部旧売価]
        ,[本部新売価]
        ,[店舗旧売価]
        ,[店舗新売価]
        ,[店舗旧単価適用区分]
        ,[店舗新単価適用区分]
        ,[前回新単価開始日]
        ,[前回本部旧売価]
        ,[前回本部新売価]
        ,[前回店舗旧売価]
        ,[前回店舗新売価]
        ,[単価単位]
        ,[発注入数]
        ,[発注単位]
        ,[消費税区分]
        ,[発注区分]
        ,[物流区分]
        ,[新二次店開始日]
        ,[二次店仕入先CD]
        ,[新二次店仕入先CD]
        ,[業者単価単位]
        ,[業者発注入数]
        ,[業者発注単位]
        ,[業者消費税区分]
        ,[業者発注区分]
        ,[業者物流区分]
        ,[業者新二次店開始日]
        ,[業者二次店仕入先CD]
        ,[業者新二次店仕入先CD]
        ,[諸口区分]
        ,[業者相場品区分]
        ,[相場品区分]
        ,[配送ﾊﾟﾀｰﾝCD]
        ,[商品情報管理区分]
        ,[登録ﾕｰｻﾞID]
        ,[登録日付]
        ,[修正ﾕｰｻﾞID]
        ,[修正日付]
        ,[企業反映ﾕｰｻﾞID]
        ,[企業反映日付]
        ,[企業更新ﾌﾗｸﾞ]
        ,[業者取扱開始日]
        ,[業者取扱終了日]
        ,[SESSIONID]
        ,[新規作成日時]
        ,[確認ﾕｰｻﾞID]
        ,[確認日付]
        ,[小数発注]
        ,[業者小数発注]
        ,[備考]
        ,[業者備考]
        ,[温度帯]
        ,[不定貫対象区分]
        ,[伝票明細入力対象区分]
        ,[消費税率区分]
        ,[新消費税区分開始日]
        ,[業者新消費税区分開始日]
        ,[新消費税区分]
        ,[業者新消費税区分]
        ,[食材承認ﾙｰﾄCD]
        ,[添付ﾌｧｲﾙID1]
        ,[添付ﾌｧｲﾙID2]
        ,[添付ﾌｧｲﾙID3]
        ,[最終更新ﾕｰｻﾞID]
        ,IsNull([最終更新日付],(CASE WHEN IsNull([修正日付],[登録日付]) > [企業反映日付] THEN IsNull([修正日付],[登録日付]) ELSE [企業反映日付] END))
		,[最終更新利用者区分]
        ,[最終更新ｽﾃｰﾀｽ]
        ,[削除予定日付]
        ,@patternNameList AS 追加配送パターン
    FROM
        DELETED
    
    
TEMPORARY_UPDATE:
    
    IF (SELECT CASE [最終更新ｽﾃｰﾀｽ] WHEN 1 THEN 'SKIP' WHEN 3 THEN 'SKIP' WHEN 4 THEN 'SKIP' WHEN 5 THEN 'SKIP' ELSE '' END FROM INSERTED) = 'SKIP'
    BEGIN
        --INSERTED.[最終更新ｽﾃｰﾀｽ]＝1(1次承認済み) or 3(差し戻し) or 4(却下) or 5(チェック) の場合は中間テーブルを更新しない
        GOTO TRIGGER_FINISHED
    END
    
    
    /*=======================================================
     *  中間テーブル[TMP_食材_売価]に影響がある
     *  以下の項目が更新された場合、DELETE-INSERT
     *  ・食材ID
     *  ・新単価開始日
     *  ・本部旧売価
     *  ・店舗旧単価適用区分
     *  ・店舗旧売価
     *  ・本部新売価
     *  ・本部新売価
     *  ・店舗新単価適用区分
     *  ・店舗新売価
     *=======================================================*/
    IF @ShokuzaiID IS NOT NULL AND @delShokuzaiID IS NOT NULL
    BEGIN
        -- 中間テーブルに影響がある項目が更新されたか判断
        SELECT
            @UpdateFlg = INSERTED.食材ID
        FROM
             DELETED
            ,INSERTED
        WHERE
             DELETED.食材ID             <> INSERTED.食材ID
          OR DELETED.新単価開始日       <> INSERTED.新単価開始日
          OR DELETED.本部旧売価         <> INSERTED.本部旧売価 
          OR DELETED.店舗旧単価適用区分 <> INSERTED.店舗旧単価適用区分 
          OR DELETED.店舗旧売価         <> INSERTED.店舗旧売価
          OR DELETED.本部新売価         <> INSERTED.本部新売価
          OR DELETED.店舗新単価適用区分 <> INSERTED.店舗新単価適用区分
          OR DELETED.店舗新売価         <> INSERTED.店舗新売価
    END
    
    /* [M_業者企業食材]削除時 または [M_業者企業食材]更新時 */
    IF (@ShokuzaiID IS NULL AND @delShokuzaiID IS NOT NULL) OR @UpdateFlg IS NOT NULL
    BEGIN
        DELETE
        FROM
            TMP_食材_売価
        FROM
            DELETED
        WHERE
            TMP_食材_売価.食材ID = DELETED.食材ID
    END
    
    /* [M_業者企業食材]登録時 または [M_業者企業食材]更新時 */
    IF (@ShokuzaiID IS NOT NULL AND @delShokuzaiID IS NULL) OR @UpdateFlg IS NOT NULL
    BEGIN
        INSERT INTO TMP_食材_売価
        (
             食材ID
            ,開始日
            ,終了日
            ,本部売価
            ,店舗単価適用区分
            ,店舗売価
        ) 
        SELECT
             INSERTED.食材ID
            ,'0000/00/00' AS 開始日
            ,INSERTED.新単価開始日 AS 終了日
            ,INSERTED.本部旧売価 AS 本部売価
            ,INSERTED.店舗旧単価適用区分 AS 店舗単価適用区分
            ,INSERTED.店舗旧売価 AS 店舗売価 
        FROM
            INSERTED
        UNION ALL
        SELECT
             INSERTED.食材ID
            ,INSERTED.新単価開始日 AS 開始日
            ,'9999/99/99' AS 終了日
            ,INSERTED.本部新売価 AS 本部売価
            ,INSERTED.店舗新単価適用区分 AS 店舗単価適用区分
            ,INSERTED.店舗新売価 AS 店舗売価 
        FROM
            INSERTED
        WHERE
            ISNULL(INSERTED.新単価開始日, '9999/99/99') <> '9999/99/99'
    END
    
    
    /*=======================================================
     *  中間テーブル[TMP_食材_仕入先配送パターン]に影響がある
     *  以下の項目が更新された場合、DELETE-INSERT
     *  ・食材ID
     *  ・配送ﾊﾟﾀｰﾝCD
     *=======================================================*/
    SET @UpdateFlg = NULL
    
    IF @ShokuzaiID IS NOT NULL AND @delShokuzaiID IS NOT NULL
    BEGIN
        -- 中間テーブルに影響がある項目が更新されたか判断
        SELECT
            @UpdateFlg = INSERTED.食材ID
        FROM
             DELETED
            ,INSERTED
        WHERE
            DELETED.食材ID      <> INSERTED.食材ID
         OR DELETED.配送ﾊﾟﾀｰﾝCD <> INSERTED.配送ﾊﾟﾀｰﾝCD
    END
    
    /* [M_業者企業食材]削除時 または [M_業者企業食材]更新時 */
    IF (@ShokuzaiID IS NULL AND @delShokuzaiID IS NOT NULL) OR @UpdateFlg IS NOT NULL
    BEGIN
        DELETE
        FROM
            TMP_食材_仕入先配送パターン
        FROM
            DELETED
        WHERE
            DELETED.食材ID = TMP_食材_仕入先配送パターン.食材ID
    END
    
    /* M_業者企業食材]登録時 または [M_業者企業食材]更新時 */
    IF (@ShokuzaiID IS NOT NULL AND @delShokuzaiID IS NULL) OR @UpdateFlg IS NOT NULL
    BEGIN
        INSERT INTO TMP_食材_仕入先配送パターン
        (
             食材ID
            ,配送ﾊﾟﾀｰﾝCD
        ) 
        SELECT
             INSERTED.食材ID
            ,INSERTED.配送ﾊﾟﾀｰﾝCD
        FROM
            INSERTED
    END

TRIGGER_FINISHED:

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

