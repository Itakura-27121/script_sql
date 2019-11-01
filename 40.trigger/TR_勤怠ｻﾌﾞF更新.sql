/* 【重要】*/
/* 当トリガは使用しないこと！！！！ */
/* 別途勤怠系の共通プログラムで、同等の機能を有している. */
/* このトリガを作成してしまうと、レスポンスダウンやデッドロックを誘発してしまうため絶対にリリースしないこと！ */
/* 2016/05/13 by 土井 */

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  TRIGGER TR_勤怠ｻﾌﾞF更新
GO

CREATE  TRIGGER [dbo].[TR_勤怠ｻﾌﾞF更新]
ON 	[dbo].[B_勤怠ｻﾌﾞF]
FOR UPDATE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■  関数名      : TR_勤怠ｻﾌﾞF更新
■  機能概要    : 勤怠ｻﾌﾞF変更時処理
■  備考        : 
■  更新履歴    : Rev 13.5.15 新規作成 by 高木
■              : Rev 13.5.30 月給人件費に変更が無ければ日別実働集計対象に登録を行わないよう修正 by 鈴木
■              : Rev 16.3.22 No.16_004 CXDネクスト連携　勤怠データ受渡しの件 by 力久
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
/* 【重要】*/
/* 当トリガは使用しないこと！！！！ */
*/
DECLARE @varSysDate varchar(19)  /* ｼｽﾃﾑ日付 */
DECLARE @varSysDateMinusOneMin varchar(19)  /* ｼｽﾃﾑ日付 - 1分*/
DECLARE @varMonthJinkenhiChangeData varchar(1) /* B_勤怠ｻﾌﾞFの月給人件費が更新前と更新後が異なるか確認用変数*/
DECLARE @varJustBeforeUpdateData varchar(1) /* B_日別実働集計対象の対応データ存在確認用変数 */
    
    /* 月給人件費の変更チェック */
    SELECT TOP 1 @varMonthJinkenhiChangeData = 'X' 
      FROM INSERTED
     INNER JOIN DELETED 
        ON INSERTED.企業CD = DELETED.企業CD 
       AND INSERTED.社員CD = DELETED.社員CD 
       AND INSERTED.年月日 = DELETED.年月日
       AND INSERTED.月給人件費 <> DELETED.月給人件費 

    IF @varMonthJinkenhiChangeData is not NULL
    BEGIN

        /* SYSTEM日付取得 */
        SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
        SET @varSysDateMinusOneMin=REPLACE(CONVERT(varchar,Dateadd(minute, -1, GETDATE()),120),'-','/')

        /* 直前にB_日別実働集計対象への更新が行われているかチェック */
        SELECT TOP 1 @varJustBeforeUpdateData = 'X'
          FROM B_日別実働集計対象 
         INNER JOIN 
                 (SELECT B_勤怠F.* 
                    FROM B_勤怠F
                   INNER JOIN 
                           (SELECT INSERTED.* 
                              FROM INSERTED 
                             INNER JOIN DELETED
                                ON INSERTED.企業CD = DELETED.企業CD 
                               AND INSERTED.社員CD = DELETED.社員CD 
                               AND INSERTED.年月日 = DELETED.年月日
                               AND INSERTED.月給人件費 <> DELETED.月給人件費 ) AS TMP_INSERTED
                      ON TMP_INSERTED.企業CD = B_勤怠F.企業CD 
                     AND TMP_INSERTED.社員CD = B_勤怠F.社員CD 
                     AND TMP_INSERTED.年月日 = B_勤怠F.年月日) AS TMP_勤怠F
            ON B_日別実働集計対象.企業CD = TMP_勤怠F.企業CD 
           AND B_日別実働集計対象.店舗CD = TMP_勤怠F.店舗CD 
           AND B_日別実働集計対象.部署CD = TMP_勤怠F.部署CD 
           AND B_日別実働集計対象.年月日 = TMP_勤怠F.年月日 
           AND B_日別実働集計対象.ﾕｰｻﾞID = 'TRIGGER' 
           AND B_日別実働集計対象.更新日付 >= @varSysDateMinusOneMin

        IF @varJustBeforeUpdateData is NULL
        BEGIN

            /* データが存在しない場合、削除、登録処理を行う */
            DELETE FROM B_日別実働集計対象
             WHERE EXISTS 
                     (SELECT B_勤怠F.* 
                        FROM B_勤怠F
                       INNER JOIN 
                               (SELECT INSERTED.* 
                                  FROM INSERTED 
                                 INNER JOIN DELETED
                                    ON INSERTED.企業CD = DELETED.企業CD 
                                   AND INSERTED.社員CD = DELETED.社員CD 
                                   AND INSERTED.年月日 = DELETED.年月日
                                   AND INSERTED.月給人件費 <> DELETED.月給人件費 ) AS TMP_INSERTED
                          ON TMP_INSERTED.企業CD = B_勤怠F.企業CD 
                         AND TMP_INSERTED.社員CD = B_勤怠F.社員CD 
                         AND TMP_INSERTED.年月日 = B_勤怠F.年月日
                       WHERE B_日別実働集計対象.企業CD = B_勤怠F.企業CD 
                         AND B_日別実働集計対象.店舗CD = B_勤怠F.店舗CD 
                         AND B_日別実働集計対象.部署CD = B_勤怠F.部署CD 
                         AND B_日別実働集計対象.年月日 = B_勤怠F.年月日) 


            INSERT INTO B_日別実働集計対象 (企業CD,店舗CD,部署CD,年月日,ﾕｰｻﾞID,更新日付) 
            SELECT DISTINCT B_勤怠F.企業CD,B_勤怠F.店舗CD,B_勤怠F.部署CD,B_勤怠F.年月日,'TRIGGER',@varSysDate
              FROM B_勤怠F
             INNER JOIN 
                     (SELECT INSERTED.* 
                        FROM INSERTED 
                       INNER JOIN DELETED
                          ON INSERTED.企業CD = DELETED.企業CD 
                         AND INSERTED.社員CD = DELETED.社員CD 
                         AND INSERTED.年月日 = DELETED.年月日
                         AND INSERTED.月給人件費 <> DELETED.月給人件費 ) AS TMP_INSERTED
                ON TMP_INSERTED.企業CD = B_勤怠F.企業CD 
               AND TMP_INSERTED.社員CD = B_勤怠F.社員CD 
               AND TMP_INSERTED.年月日 = B_勤怠F.年月日

        END
    END