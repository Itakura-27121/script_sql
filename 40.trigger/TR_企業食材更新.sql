SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP TRIGGER TR_企業食材更新
GO


CREATE TRIGGER TR_企業食材更新
ON M_企業食材
FOR INSERT,UPDATE,DELETE
AS
/************************************************************************
 *  オブジェクト: TR_企業食材更新
 *  機能概要    : [M_企業食材]変更時の履歴保持対応
 *  備考        : ★注意★
 *              : このトリガーの処理の都合上、[M_企業食材]のSQLによる更新は1件ずつ行うこと
 *              : 
 *              : 以下を実施
 *              : ・[M_履歴_業者企業食材]へのINSERT
 *              : ・[M_食材企業単価一覧]のDELETE-INSERT
 *              : ・[M_食材中間テーブル生成管理].[生成ﾌﾗｸﾞ]のUPDATE
 *              : ・[TMP_食材_配送部門配送パターン]のDELETE-INSERT(中間テーブルに影響があった場合)
 *  更新履歴    : Rev 7.4.16   新規作成 by 山村
 *              : Rev 10.6.23  企業CD存在ﾁｪｯｸ削除 by oisi
 *              : Rev 11.10.14 M_食材企業単価一覧の処理追加 by 鈴木
 *              : Rev 13.1.25  項目『自社管理項目』追加 by 鈴木
 *              : Rev 13.5.27  項目『ロス管理対象区分』『新半製品開始日』『新半製品原価』追加 by 佐藤
 *              : Rev 14.1.16  項目『食材親CD』追加 by 吉村
 *              : Rev 14.1.16  項目『半製品取扱開始日』『半製品取扱終了日』追加 by 安田
 *              : Rev 17.9.19  No.17_052 食材マスタの中間テーブル構築(s-768) by 吉村み
 *              : Rev 18.5.18  No.18_027 【ウオクニ】小分け可否設定、発注入力画面のPHP対応 項目追加対応 by 鈴木
 *              : Rev 19.1.25  No.18_041 食材マスタ関連機能改修(s-715,s-756,s-798,s-797,s-802,s-847,s-859,s-873) 以下の項目を追加 by 吉村
 *              :              [相場品初期単価],[調理単位2使用区分],[調理単位2CD],[調理倍率2],[廃棄率2]
 *              :              ,[調理単位3使用区分],[調理単位3CD],[調理倍率3],[廃棄率3]
 *              :              ,[半製品添付ﾌｧｲﾙID1],[半製品添付ﾌｧｲﾙID2],[半製品添付ﾌｧｲﾙID3]
 *              :              ,[最終更新ﾕｰｻﾞID],[最終更新日付],[最終更新利用者区分],[最終更新ｽﾃｰﾀｽ],[削除予定日付],[追加本部配送パターン]
 ************************************************************************/
    DECLARE @Kigyo              int             -- 企業CD（新）
    DECLARE @delKigyo           int             -- 企業CD（旧）
    DECLARE @delKigyoShokuzaiCd varchar(13)     -- 企業食材CD（旧）
    DECLARE @varSysDate         varchar(19)     -- SYSTEM日付
    DECLARE @varUserID          varchar(8)      -- ﾕｰｻﾞID（新）
    DECLARE @varUpdateDate      varchar(19)     -- 更新日付（新）
    DECLARE @UpdateFlg          int             -- 更新ﾌﾗｸﾞ(中間テーブルに影響がある項目が更新されたか判断するﾌﾗｸﾞ) 
    DECLARE @patternName        varchar(20)     -- 配送パターン名称
    DECLARE @patternNameList    varchar(100)    -- 配送パターン名称の"、"区切り文字列
    
    SET @Kigyo = NULL
    SET @delKigyo = NULL
    SET @varUserID = NULL
    SET @varUpdateDate = NULL
    SET @UpdateFlg = NULL
    SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')   --SYSTEM日付取得
    
    SELECT @Kigyo = 企業CD, @varUserID = ﾕｰｻﾞID, @varUpdateDate = 更新日付 FROM INSERTED
    SELECT @delKigyo = 企業CD, @delKigyoShokuzaiCd = [企業食材CD] FROM DELETED
    
    DECLARE PATTERN_NAME_CURSOR CURSOR FOR
        SELECT
            ISNULL([M_配送ﾊﾟﾀｰﾝ].[配送ﾊﾟﾀｰﾝ名称], '(' + CONVERT(VARCHAR, [M_配送部門追加配送ﾊﾟﾀｰﾝ].[配送ﾊﾟﾀｰﾝCD]) + ')') AS 名称
        FROM
            [M_配送部門追加配送ﾊﾟﾀｰﾝ]
        LEFT JOIN
             [M_配送ﾊﾟﾀｰﾝ] WITH(NOLOCK)
          ON [M_配送ﾊﾟﾀｰﾝ].[企業CD] = [M_配送部門追加配送ﾊﾟﾀｰﾝ].[企業CD]
         AND [M_配送ﾊﾟﾀｰﾝ].[配送ﾊﾟﾀｰﾝCD] = [M_配送部門追加配送ﾊﾟﾀｰﾝ].[配送ﾊﾟﾀｰﾝCD]
        WHERE [M_配送部門追加配送ﾊﾟﾀｰﾝ].[企業CD] = @delKigyo
          AND [M_配送部門追加配送ﾊﾟﾀｰﾝ].[企業食材CD] = @delKigyoShokuzaiCd
        ORDER BY
            [M_配送部門追加配送ﾊﾟﾀｰﾝ].[配送ﾊﾟﾀｰﾝCD]
    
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
    INSERT INTO [M_履歴_企業食材]
    (
         [企業CD]
        ,[企業食材CD]
        ,[企業食材名称]
        ,[企業食材ｶﾅ名称]
        ,[半製品区分]
        ,[新仕入先開始日]
        ,[旧食材ID]
        ,[新食材ID]
        ,[大分類CD]
        ,[中分類CD]
        ,[配送区分]
        ,[配送部門CD]
        ,[調理単位CD]
        ,[調理倍率]
        ,[廃棄率]
        ,[仕入区分]
        ,[経費区分]
        ,[棚番CD]
        ,[本部在庫単位]
        ,[本部発注単位]
        ,[本部入数]
        ,[新振替単価開始日]
        ,[振替単価]
        ,[振替単価適用区分]
        ,[新振替単価]
        ,[新振替単価適用区分]
        ,[半製品原価]
        ,[本部配送ﾊﾟﾀｰﾝCD]
        ,[商品区分]
        ,[自社管理項目]
        ,[ロス管理対象区分]
        ,[新半製品開始日]
        ,[新半製品原価]
        ,[食材親CD]
        ,[半製品取扱開始日]
        ,[半製品取扱終了日]
        ,[小分け対象ﾌﾗｸﾞ]
        ,[ﾕｰｻﾞID]
        ,[更新日付]
        ,[相場品初期単価]
        ,[調理単位2使用区分]
        ,[調理単位2CD]
        ,[調理倍率2]
        ,[廃棄率2]
        ,[調理単位3使用区分]
        ,[調理単位3CD]
        ,[調理倍率3]
        ,[廃棄率3]
        ,[半製品添付ﾌｧｲﾙID1]
        ,[半製品添付ﾌｧｲﾙID2]
        ,[半製品添付ﾌｧｲﾙID3]
        ,[最終更新ﾕｰｻﾞID]
        ,[最終更新日付]
        ,[最終更新利用者区分]
        ,[最終更新ｽﾃｰﾀｽ]
        ,[削除予定日付]
        ,[追加本部配送パターン]
    )
    SELECT
         [企業CD]
        ,[企業食材CD]
        ,[企業食材名称]
        ,[企業食材ｶﾅ名称]
        ,[半製品区分]
        ,[新仕入先開始日]
        ,[旧食材ID]
        ,[新食材ID]
        ,[大分類CD]
        ,[中分類CD]
        ,[配送区分]
        ,[配送部門CD]
        ,[調理単位CD]
        ,[調理倍率]
        ,[廃棄率]
        ,[仕入区分]
        ,[経費区分]
        ,[棚番CD]
        ,[本部在庫単位]
        ,[本部発注単位]
        ,[本部入数]
        ,[新振替単価開始日]
        ,[振替単価]
        ,[振替単価適用区分]
        ,[新振替単価]
        ,[新振替単価適用区分]
        ,[半製品原価]
        ,[本部配送ﾊﾟﾀｰﾝCD]
        ,[商品区分]
        ,[自社管理項目]
        ,[ロス管理対象区分]
        ,[新半製品開始日]
        ,[新半製品原価]
        ,[食材親CD]
        ,[半製品取扱開始日]
        ,[半製品取扱終了日]
        ,[小分け対象ﾌﾗｸﾞ]
        ,[ﾕｰｻﾞID]
        ,[更新日付]
        ,[相場品初期単価]
        ,[調理単位2使用区分]
        ,[調理単位2CD]
        ,[調理倍率2]
        ,[廃棄率2]
        ,[調理単位3使用区分]
        ,[調理単位3CD]
        ,[調理倍率3]
        ,[廃棄率3]
        ,[半製品添付ﾌｧｲﾙID1]
        ,[半製品添付ﾌｧｲﾙID2]
        ,[半製品添付ﾌｧｲﾙID3]
        ,[最終更新ﾕｰｻﾞID]
        ,IsNull([最終更新日付],[更新日付])
        ,[最終更新利用者区分]
        ,[最終更新ｽﾃｰﾀｽ]
        ,[削除予定日付]
        ,@patternNameList AS 追加本部配送パターン
    FROM
        DELETED
    
    
    /*=======================================================
     *  [M_食材企業単価一覧]のDELETE-INSERT
     *=======================================================*/
    DELETE FROM
        [M_食材企業単価一覧]
    WHERE
        EXISTS
        (
            SELECT
                *
            FROM
                DELETED
            WHERE
                DELETED.[企業CD] = [M_食材企業単価一覧].[企業CD]
            AND DELETED.[企業食材CD] = [M_食材企業単価一覧].[企業食材CD]
        )
    
    /* M_食材企業単価一覧にデータ登録 */
    --旧食材ID
    INSERT INTO M_食材企業単価一覧
    ( 
         企業CD
        ,企業食材CD
        ,開始日
        ,終了日
        ,食材ID
        ,配送区分
        ,配送部門CD
        ,仕入先CD
    ) 
    SELECT
         INSERTED.企業CD
        ,INSERTED.企業食材CD
        ,'0000/00/00' AS 開始日
        ,INSERTED.新仕入先開始日 AS 終了日
        ,INSERTED.旧食材ID
        ,INSERTED.配送区分
        ,INSERTED.配送部門CD
        ,CASE WHEN INSERTED.半製品区分 = 1 THEN 0 ELSE ISNULL(M_業者企業食材.業者CD,0) END 
    FROM
        INSERTED
    LEFT JOIN M_業者企業食材 WITH (NOLOCK)
      ON INSERTED.旧食材ID = M_業者企業食材.食材ID
    
    --新食材ID
    INSERT INTO M_食材企業単価一覧
    (
         企業CD
        ,企業食材CD
        ,開始日
        ,終了日
        ,食材ID
        ,配送区分
        ,配送部門CD
        ,仕入先CD
    )
    SELECT
         INSERTED.企業CD
        ,INSERTED.企業食材CD
        ,INSERTED.新仕入先開始日 AS 開始日
        ,'9999/99/99' AS 終了日
        ,INSERTED.新食材ID
        ,INSERTED.配送区分
        ,INSERTED.配送部門CD
        ,CASE WHEN INSERTED.半製品区分 = 1 THEN 0 ELSE ISNULL(M_業者企業食材.業者CD,0) END
    FROM
        INSERTED 
    LEFT JOIN M_業者企業食材 WITH (NOLOCK) 
      ON INSERTED.新食材ID = M_業者企業食材.食材ID 
    WHERE
        IsNull(INSERTED.新仕入先開始日, '9999/99/99') <> '9999/99/99'
    
    
    /*=======================================================
     *  必要な場合、[M_食材中間テーブル生成管理]の生成フラグを立てる
     *=======================================================*/
    /* 中間テーブルに影響がある項目が更新されたか判断 */
    IF @Kigyo IS NOT NULL AND @delKigyo IS NOT NULL
    BEGIN
        SELECT
            @UpdateFlg = INSERTED.企業CD
        FROM
             DELETED
            ,INSERTED 
        WHERE
            DELETED.企業CD         <> INSERTED.企業CD
         OR DELETED.企業食材CD     <> INSERTED.企業食材CD
         OR DELETED.新仕入先開始日 <> INSERTED.新仕入先開始日
         OR DELETED.旧食材ID       <> INSERTED.旧食材ID
         OR DELETED.新食材ID       <> INSERTED.新食材ID
         OR DELETED.配送区分       <> INSERTED.配送区分
         OR DELETED.配送部門CD     <> INSERTED.配送部門CD
         OR DELETED.半製品区分     <> INSERTED.半製品区分
    END
    
    UPDATE M_食材中間テーブル生成管理
    SET
         生成ﾌﾗｸﾞ = 1
        ,ﾕｰｻﾞID = ISNULL(@varUserID, 'TRIGGER')
        ,更新日付 = ISNULL(@varUpdateDate, @varSysDate) 
    FROM
        ( 
            /* [M_企業食材]削除時 または [M_企業食材]更新時 */
            SELECT
              DELETED.企業CD
            FROM
              DELETED 
            WHERE
              (@Kigyo IS NULL AND @delKigyo IS NOT NULL) 
              OR (@UpdateFlg IS NOT NULL)
            UNION 
            /* [M_企業食材]登録時 または [M_企業食材]更新時 */
            SELECT
              INSERTED.企業CD
            FROM
              INSERTED 
            WHERE
              (@Kigyo IS NOT NULL AND @delKigyo IS NULL) 
              OR (@UpdateFlg IS NOT NULL) 
        ) WK 
    WHERE
        WK.企業CD = M_食材中間テーブル生成管理.企業CD 
    
    
    /*=======================================================
     *  中間テーブル[TMP_食材_配送部門配送パターン]に影響がある
     *  以下の項目が更新された場合、DELETE-INSERT
     *  ・企業CD
     *  ・企業食材CD
     *  ・本部配送ﾊﾟﾀｰﾝCD
     *  ・配送区分
     *  ・配送部門CD
     *=======================================================*/
    SET @UpdateFlg = NULL
    
    IF @Kigyo IS NOT NULL AND @delKigyo IS NOT NULL
    BEGIN
        -- 中間テーブルに影響がある項目が更新されたか判断
        SELECT
            @UpdateFlg = INSERTED.企業CD
        FROM
             DELETED
            ,INSERTED
        WHERE
            DELETED.企業CD          <> INSERTED.企業CD
         OR DELETED.企業食材CD      <> INSERTED.企業食材CD
         OR DELETED.本部配送ﾊﾟﾀｰﾝCD <> INSERTED.本部配送ﾊﾟﾀｰﾝCD
         OR DELETED.配送区分        <> INSERTED.配送区分
         OR DELETED.配送部門CD      <> INSERTED.配送部門CD
    END
    
    /* [M_企業食材]削除時 または [M_企業食材]更新時 */
    IF (@Kigyo IS NULL AND @delKigyo IS NOT NULL) OR @UpdateFlg IS NOT NULL
    BEGIN
        DELETE
        FROM
            TMP_食材_配送部門配送パターン
        FROM
            DELETED
        WHERE
            DELETED.企業CD = TMP_食材_配送部門配送パターン.企業CD 
        AND DELETED.企業食材CD = TMP_食材_配送部門配送パターン.企業食材CD
    END
    
    /* [M_企業食材]登録時 または [M_企業食材]更新時 */
    IF (@Kigyo IS NOT NULL AND @delKigyo IS NULL) OR @UpdateFlg IS NOT NULL
    BEGIN
        INSERT INTO TMP_食材_配送部門配送パターン
        (
             企業CD
            ,企業食材CD
            ,配送ﾊﾟﾀｰﾝCD
            ,配送ﾊﾟﾀｰﾝ名称
        ) 
        SELECT
             INSERTED.企業CD
            ,INSERTED.企業食材CD
            ,INSERTED.本部配送ﾊﾟﾀｰﾝCD AS 配送ﾊﾟﾀｰﾝCD
            ,CASE INSERTED.本部配送ﾊﾟﾀｰﾝCD WHEN 0 THEN '基本配送' ELSE M_配送ﾊﾟﾀｰﾝ.配送ﾊﾟﾀｰﾝ名称 END AS 配送ﾊﾟﾀｰﾝ名称
        FROM
            INSERTED 
        LEFT JOIN M_配送ﾊﾟﾀｰﾝ WITH (NOLOCK)
          ON M_配送ﾊﾟﾀｰﾝ.企業CD = INSERTED.企業CD
         AND M_配送ﾊﾟﾀｰﾝ.配送ﾊﾟﾀｰﾝCD = INSERTED.本部配送ﾊﾟﾀｰﾝCD
        WHERE
          INSERTED.配送区分 = 1
          OR INSERTED.配送部門CD <> 0
    END

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

