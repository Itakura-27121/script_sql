if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_日別実働時間_月給加算]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VB_日別実働時間_月給加算]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VB_日別実働時間_月給加算]
 *  備考        : 勤怠集計表（部署）などで使用
 *              : 
 *  更新履歴    : Rev 12.10.11 新規作成 BY 吉村
 *              : Rev 13.2.26  B_勤怠ｻﾌﾞFの店舗・部署について、M_社員の所属から取得してきていたので修正 BY 吉村
 *              : 
 ************************************************************************/


    CREATE VIEW VB_日別実働時間_月給加算
    
    AS
    
    SELECT
         TMP_KEY.[企業CD]
        ,[Z_年月日].[年月日]
        ,0 AS [年度]
        ,TMP_KEY.[店舗CD]
        ,TMP_KEY.[部署CD]
        ,ISNULL([B_日別実働時間F].[人数], 0) AS 人数
        ,ISNULL([B_日別実働時間F].[実労働時間], 0) AS 実労働時間
        ,ISNULL([B_日別実働時間F].[応援時間IN], 0) AS 応援時間IN
        ,ISNULL([B_日別実働時間F].[応援時間OUT], 0) AS 応援時間OUT
        --,CASE [M_勤怠基本].[金額計算端数] WHEN 0 THEN '切上' WHEN 1 THEN '切捨' WHEN 2 THEN '四捨五入' END AS [金額計算端数]
        ,CASE [M_勤怠基本].[金額計算端数]
         WHEN 0 THEN CEILING(ISNULL([B_日別実働時間F].[人件費], 0) + ISNULL(月給社員.月給人件費, 0) + ISNULL(月給ＰＡ.月給人件費, 0))
         WHEN 1 THEN FLOOR(ISNULL([B_日別実働時間F].[人件費], 0) + ISNULL(月給社員.月給人件費, 0) + ISNULL(月給ＰＡ.月給人件費, 0))
         ELSE ROUND(ISNULL([B_日別実働時間F].[人件費], 0) + ISNULL(月給社員.月給人件費, 0) + ISNULL(月給ＰＡ.月給人件費, 0), 0)
         END AS 人件費
        ,ISNULL([B_日別実働時間F].[社員実労H], 0) AS 社員実労H
        ,ISNULL([B_日別実働時間F].[PA実労H], 0) AS PA実労H
        ,CASE [M_勤怠基本].[金額計算端数]
         WHEN 0 THEN CEILING(ISNULL([B_日別実働時間F].[社員人件費], 0) + ISNULL(月給社員.月給人件費, 0))
         WHEN 1 THEN FLOOR(ISNULL([B_日別実働時間F].[社員人件費], 0) + ISNULL(月給社員.月給人件費, 0))
         ELSE ROUND(ISNULL([B_日別実働時間F].[社員人件費], 0) + ISNULL(月給社員.月給人件費, 0), 0)
         END AS 社員人件費
        ,CASE [M_勤怠基本].[金額計算端数]
         WHEN 0 THEN CEILING(ISNULL([B_日別実働時間F].[PA人件費], 0) + ISNULL(月給ＰＡ.月給人件費, 0))
         WHEN 1 THEN FLOOR(ISNULL([B_日別実働時間F].[PA人件費], 0) + ISNULL(月給ＰＡ.月給人件費, 0))
         ELSE ROUND(ISNULL([B_日別実働時間F].[PA人件費], 0) + ISNULL(月給ＰＡ.月給人件費, 0), 0)
         END AS PA人件費
        ,[B_日別実働時間F].[ﾕｰｻﾞID]
        ,[B_日別実働時間F].[更新日付]
     FROM [Z_年月日]
    CROSS JOIN 
     (SELECT DISTINCT
             [企業CD]
            ,[店舗CD]
            ,[部署CD]
         FROM [B_日別実働時間F]
     ) AS TMP_KEY
     LEFT JOIN [M_店舗]
       ON [M_店舗].[企業CD] = TMP_KEY.[企業CD]
      AND [M_店舗].[店舗CD] = TMP_KEY.[店舗CD]
     LEFT JOIN [M_企業修正]
       AS FC判定用企業修正
       ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]
      AND FC判定用企業修正.FC店舗設定 = 1
     LEFT JOIN [M_勤怠基本]
       ON [M_勤怠基本].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], TMP_KEY.[企業CD])
     LEFT JOIN [B_日別実働時間F]
       ON [B_日別実働時間F].[企業CD] = TMP_KEY.[企業CD]
      AND [B_日別実働時間F].[年月日] = [Z_年月日].[年月日]
      AND [B_日別実働時間F].[店舗CD] = TMP_KEY.[店舗CD]
      AND [B_日別実働時間F].[部署CD] = TMP_KEY.[部署CD]
     LEFT JOIN 
     (SELECT
             [B_勤怠F].[企業CD]
            ,[B_勤怠F].[店舗CD]
            ,[B_勤怠F].[部署CD]
            ,[B_勤怠F].[年月日]
            ,SUM(B_勤怠ｻﾌﾞF.[月給人件費]) AS [月給人件費]
         FROM [B_勤怠F]
        INNER JOIN [B_勤怠ｻﾌﾞF]
           ON [B_勤怠ｻﾌﾞF].[企業CD] = [B_勤怠F].[企業CD]
          AND [B_勤怠ｻﾌﾞF].[社員CD] = [B_勤怠F].[社員CD]
          AND [B_勤怠ｻﾌﾞF].[年月日] = [B_勤怠F].[年月日]
         LEFT JOIN [M_社員]
           ON [M_社員].[企業CD] = [B_勤怠F].[企業CD]
          AND [M_社員].[社員CD] = [B_勤怠F].[社員CD]
         LEFT JOIN [M_店舗]
           ON [M_店舗].[企業CD] = [B_勤怠F].[企業CD]
          AND [M_店舗].[店舗CD] = [B_勤怠F].[店舗CD]
         LEFT JOIN [M_企業修正]
           AS FC判定用企業修正
           ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]
          AND FC判定用企業修正.[ＦＣ店舗設定] = 1
         LEFT JOIN [M_勤怠基本勤務区分設定]
           AS 標準勤務区分設定
           ON 標準勤務区分設定.[企業CD] = 0
          AND 標準勤務区分設定.[区分] = [B_勤怠F].[勤務区分]
         LEFT JOIN [M_勤怠基本勤務区分設定]
           ON [M_勤怠基本勤務区分設定].[企業CD] = IsNull(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
          AND [M_勤怠基本勤務区分設定].[区分] = [B_勤怠F].[勤務区分]
        WHERE [M_社員].[社員区分] = 0
          AND ISNULL([M_勤怠基本勤務区分設定].[種別], 標準勤務区分設定.[種別]) <> 0
        GROUP BY
             [B_勤怠F].[企業CD]
            ,[B_勤怠F].[店舗CD]
            ,[B_勤怠F].[部署CD]
            ,[B_勤怠F].[年月日]
     ) AS 月給社員
       ON 月給社員.[企業CD] = TMP_KEY.[企業CD]
      AND 月給社員.[年月日] = [Z_年月日].[年月日]
      AND 月給社員.[店舗CD] = TMP_KEY.[店舗CD]
      AND 月給社員.[部署CD] = TMP_KEY.[部署CD]
     LEFT JOIN 
     (SELECT
         [B_勤怠F].[企業CD]
        ,[B_勤怠F].[店舗CD]
        ,[B_勤怠F].[部署CD]
        ,[B_勤怠F].[年月日]
        ,SUM(B_勤怠ｻﾌﾞF.[月給人件費]) AS [月給人件費]
         FROM [B_勤怠F]
        INNER JOIN [B_勤怠ｻﾌﾞF]
           ON [B_勤怠ｻﾌﾞF].[企業CD] = [B_勤怠F].[企業CD]
          AND [B_勤怠ｻﾌﾞF].[社員CD] = [B_勤怠F].[社員CD]
          AND [B_勤怠ｻﾌﾞF].[年月日] = [B_勤怠F].[年月日]
         LEFT JOIN [M_社員]
           ON [M_社員].[企業CD] = [B_勤怠F].[企業CD]
          AND [M_社員].[社員CD] = [B_勤怠F].[社員CD]
         LEFT JOIN [M_店舗]
           ON [M_店舗].[企業CD] = [B_勤怠F].[企業CD]
          AND [M_店舗].[店舗CD] = [B_勤怠F].[店舗CD]
         LEFT JOIN [M_企業修正]
           AS FC判定用企業修正
           ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]
          AND FC判定用企業修正.[ＦＣ店舗設定] = 1
         LEFT JOIN [M_勤怠基本勤務区分設定]
           AS 標準勤務区分設定
           ON 標準勤務区分設定.[企業CD] = 0
          AND 標準勤務区分設定.[区分] = [B_勤怠F].[勤務区分]
         LEFT JOIN [M_勤怠基本勤務区分設定]
           ON [M_勤怠基本勤務区分設定].[企業CD] = IsNull(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
          AND [M_勤怠基本勤務区分設定].[区分] = [B_勤怠F].[勤務区分]
        WHERE [M_社員].[社員区分] <> 0
          AND ISNULL([M_勤怠基本勤務区分設定].[種別], 標準勤務区分設定.[種別]) <> 0
        GROUP BY
             [B_勤怠F].[企業CD]
            ,[B_勤怠F].[店舗CD]
            ,[B_勤怠F].[部署CD]
            ,[B_勤怠F].[年月日]
     ) AS 月給ＰＡ
       ON 月給ＰＡ.[企業CD] = TMP_KEY.[企業CD]
      AND 月給ＰＡ.[年月日] = [Z_年月日].[年月日]
      AND 月給ＰＡ.[店舗CD] = TMP_KEY.[店舗CD]
      AND 月給ＰＡ.[部署CD] = TMP_KEY.[部署CD]

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

