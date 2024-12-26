IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[P_TEMPLATE洗い替え後_タイムレコーダー]') AND OBJECTPROPERTY(id, N'IsProcedure') = 1)
    DROP PROCEDURE [dbo].[P_TEMPLATE洗い替え後_タイムレコーダー]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

CREATE  PROCEDURE [dbo].[P_TEMPLATE洗い替え後_タイムレコーダー]
	 @TopLevelCodeFrom 			numeric(8,0)	/* 企業CD From */
	,@TopLevelCodeTo 			numeric(8,0)	/* 企業CD To   */
	,@BaseDateTime				nvarchar(16)	/* 基点日時    */
AS
/************************************************************************
 *  オブジェクト: [P_TEMPLATE洗い替え後_タイムレコーダー]
 *  機能概要    : 業務種別 = 7(タイムレコーダー)で洗い替え後のデータ修正処理
 *  引数        : @TopLevelCodeFrom : 企業CD From
 *              : @TopLevelCodeTo   : 企業CD To
 *              : @BaseDateTime     : 基点日時
 *  戻り値      : エラーコード（正常時０）
 *  備考        : 
 *  更新履歴    : Rev 24.12.17  V2A9-1094 勤怠打刻の反映処理改修の件（s-1357） by 森口
 ************************************************************************/

SET NoCount ON

BEGIN TRANSACTION

/* ローカル一時ﾃｰﾌﾞﾙ作成 */
CREATE TABLE #local_table (
	企業CD numeric(8, 0),
	年月日 nvarchar(10),
	社員CD numeric(9, 0),
	打刻時間 nvarchar(16),
);

/* 一時ﾃｰﾌﾞﾙにデータを登録 */
INSERT INTO #local_table
SELECT 企業CD
     , 年月日
     , 社員CD
     , MIN(打刻時間)
  FROM (SELECT ROW_NUMBER() OVER(PARTITION BY 企業CD, 社員CD ORDER BY 年月日 DESC) Num
             , 企業CD
             , 年月日
             , 社員CD
             , 打刻出勤時間 打刻時間
          FROM B_勤怠実績F
         WHERE 企業CD BETWEEN @TopLevelCodeFrom AND @TopLevelCodeTo
         UNION 
        SELECT ROW_NUMBER() OVER(PARTITION BY 企業CD, 社員CD ORDER BY 年月日 DESC) Num
             , 企業CD
             , 年月日
             , 社員CD
             , 打刻退勤時間 打刻時間
          FROM B_勤怠実績F
         WHERE 企業CD BETWEEN @TopLevelCodeFrom AND @TopLevelCodeTo
         UNION 
        SELECT ROW_NUMBER() OVER(PARTITION BY 企業CD, 社員CD ORDER BY 年月日 DESC) Num
             , 企業CD
             , 年月日
             , 社員CD
             , 打刻休憩1開始時間 打刻時間
          FROM B_勤怠実績F
         WHERE 企業CD BETWEEN @TopLevelCodeFrom AND @TopLevelCodeTo
         UNION
        SELECT ROW_NUMBER() OVER(PARTITION BY 企業CD, 社員CD ORDER BY 年月日 DESC) Num
             , 企業CD
             , 年月日
             , 社員CD
             , 打刻休憩1終了時間 打刻時間
          FROM B_勤怠実績F
         WHERE 企業CD BETWEEN @TopLevelCodeFrom AND @TopLevelCodeTo
         UNION 
        SELECT ROW_NUMBER() OVER(PARTITION BY 企業CD, 社員CD ORDER BY 年月日 DESC) Num
             , 企業CD
             , 年月日
             , 社員CD
             , 打刻休憩2開始時間 打刻時間
          FROM B_勤怠実績F
         WHERE 企業CD BETWEEN @TopLevelCodeFrom AND @TopLevelCodeTo
         UNION
        SELECT ROW_NUMBER() OVER(PARTITION BY 企業CD, 社員CD ORDER BY 年月日 DESC) Num
             , 企業CD
             , 年月日
             , 社員CD
             , 打刻休憩2終了時間 打刻時間
          FROM B_勤怠実績F
         WHERE 企業CD BETWEEN @TopLevelCodeFrom AND @TopLevelCodeTo
         UNION 
        SELECT ROW_NUMBER() OVER(PARTITION BY 企業CD, 社員CD ORDER BY 年月日 DESC) Num
             , 企業CD
             , 年月日
             , 社員CD
             , 打刻休憩3開始時間 打刻時間
          FROM B_勤怠実績F
         WHERE 企業CD BETWEEN @TopLevelCodeFrom AND @TopLevelCodeTo
         UNION
        SELECT ROW_NUMBER() OVER(PARTITION BY 企業CD, 社員CD ORDER BY 年月日 DESC) Num
             , 企業CD
             , 年月日
             , 社員CD
             , 打刻休憩3終了時間 打刻時間
          FROM B_勤怠実績F
         WHERE 企業CD BETWEEN @TopLevelCodeFrom AND @TopLevelCodeTo) TMP
 WHERE TMP.Num = 1
   AND ISDATE(TMP.打刻時間) = 1
 GROUP BY 企業CD
        , 年月日
        , 社員CD

/* B_応援実績Fの更新 */
UPDATE B_応援実績F
   SET 年月日 = LEFT(@BaseDateTime, 10)
     , 打刻応援開始時間 = CASE WHEN 打刻応援開始時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻応援開始時間), 'yyyy/MM/dd HH:mm')
                               ELSE '' END
     , 打刻応援終了時間 = CASE WHEN 打刻応援終了時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻応援終了時間), 'yyyy/MM/dd HH:mm')
                               ELSE '' END
     , 応援開始時間 = CASE WHEN 打刻応援開始時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻応援開始時間), 'HH:mm')
                           ELSE '' END
     , 応援終了時間 = CASE WHEN 打刻応援終了時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻応援終了時間), 'HH:mm')
                               ELSE '' END
  FROM #local_table TMP
 WHERE B_応援実績F.企業CD = TMP.企業CD
   AND B_応援実績F.年月日 = TMP.年月日
   AND B_応援実績F.社員CD = TMP.社員CD

/* B_ﾀｲﾑﾚｺｰﾀﾞｰF2018の更新 */
UPDATE B_ﾀｲﾑﾚｺｰﾀﾞｰF2018
   SET 年月日 = LEFT(@BaseDateTime, 10)
     , 打刻日時 = CASE WHEN 打刻日時 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻日時), 'yyyy/MM/dd HH:mm')
                       ELSE '' END
     , まるめ時刻 = CASE WHEN 打刻日時 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻日時), 'HH:mm')
                         ELSE '' END
  FROM #local_table TMP
 WHERE B_ﾀｲﾑﾚｺｰﾀﾞｰF2018.企業CD = TMP.企業CD
   AND B_ﾀｲﾑﾚｺｰﾀﾞｰF2018.年月日 = TMP.年月日
   AND B_ﾀｲﾑﾚｺｰﾀﾞｰF2018.社員CD = TMP.社員CD

/* B_勤怠実績Fの更新 */
UPDATE B_勤怠実績F
   SET 年月日 = LEFT(@BaseDateTime, 10)
     , 打刻出勤時間 = CASE WHEN 打刻出勤時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻出勤時間), 'yyyy/MM/dd HH:mm')
                           ELSE '' END
     , 打刻退勤時間 = CASE WHEN 打刻退勤時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻退勤時間), 'yyyy/MM/dd HH:mm')
                           ELSE '' END
     , 打刻休憩1開始時間 = CASE WHEN 打刻休憩1開始時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻休憩1開始時間), 'yyyy/MM/dd HH:mm')
                                ELSE '' END
     , 打刻休憩1終了時間 = CASE WHEN 打刻休憩1終了時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻休憩1終了時間), 'yyyy/MM/dd HH:mm')
                                ELSE '' END
     , 打刻休憩2開始時間 = CASE WHEN 打刻休憩2開始時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻休憩2開始時間), 'yyyy/MM/dd HH:mm')
                                ELSE '' END
     , 打刻休憩2終了時間 = CASE WHEN 打刻休憩2終了時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻休憩2終了時間), 'yyyy/MM/dd HH:mm')
                                ELSE '' END
     , 打刻休憩3開始時間 = CASE WHEN 打刻休憩3開始時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻休憩3開始時間), 'yyyy/MM/dd HH:mm')
                                ELSE '' END
     , 打刻休憩3終了時間 = CASE WHEN 打刻休憩3終了時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻休憩3終了時間), 'yyyy/MM/dd HH:mm')
                                ELSE '' END
     , 出勤時間 = CASE WHEN 打刻出勤時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻出勤時間), 'HH:mm')
                       ELSE '' END
     , 退勤時間 = CASE WHEN 打刻退勤時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻退勤時間), 'HH:mm')
                           ELSE '' END
     , 休憩1開始時間 = CASE WHEN 打刻休憩1開始時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻休憩1開始時間), 'HH:mm')
                            ELSE '' END
     , 休憩1終了時間 = CASE WHEN 打刻休憩1終了時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻休憩1終了時間), 'HH:mm')
                            ELSE '' END
     , 休憩2開始時間 = CASE WHEN 打刻休憩2開始時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻休憩2開始時間), 'HH:mm')
                            ELSE '' END
     , 休憩2終了時間 = CASE WHEN 打刻休憩2終了時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻休憩2終了時間), 'HH:mm')
                            ELSE '' END
     , 休憩3開始時間 = CASE WHEN 打刻休憩3開始時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻休憩3開始時間), 'HH:mm')
                            ELSE '' END
     , 休憩3終了時間 = CASE WHEN 打刻休憩3終了時間 != '' THEN FORMAT(DATEADD(MINUTE, DATEDIFF(MINUTE, TMP.打刻時間, @BaseDateTime), 打刻休憩3終了時間), 'HH:mm')
                            ELSE '' END
  FROM #local_table TMP
 WHERE B_勤怠実績F.企業CD = TMP.企業CD
   AND B_勤怠実績F.年月日 = TMP.年月日
   AND B_勤怠実績F.社員CD = TMP.社員CD

COMMIT TRANSACTION
RETURN 0

/* エラー時処理 */
Error_RollBack:
    ROLLBACK TRANSACTION
    RETURN -1

