if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[B_勤怠実績締F]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[B_勤怠実績締F]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [B_勤怠実績締F]
 *  備考        : 当View作成の経緯について
 *              : ・現在の[B_勤怠実績締F2024]の旧版に相当するテーブル[B_勤怠実績締F]が存在していた。
 *              : ・旧テーブル[B_勤怠実績締F]から新テーブル[B_勤怠実績締F2024]への世代交代に伴い、
 *              :   新テーブルのデータを旧テーブルと同じ構造で取得することを目的とし、当Viewが作成された。
 *              : ・一般的なViewのように頭文字が『V』でないのは、旧テーブル時代から[B_勤怠実績締F]を参照していた各機能のソース修正を極力避けたため。
 *              : 当Viewは、社員・PAどちらにおいても締が一度もされていない店舗は返さない（旧テーブルではそのような店舗も一部存在した）
 *  更新履歴    : Rev 25.1.23  V2A9-870 勤怠締プログラム強化（s-1270） by 松本
 ************************************************************************/


    CREATE VIEW B_勤怠実績締F
    
    AS
    
    SELECT 
       [M_店舗].[企業CD]
     , [M_店舗].[店舗CD]
     , ISNULL(勤怠実績締_社員.[締年月度], '') AS 締年月度
     , ISNULL(勤怠実績締_ＰＡ.[締年月度], '') AS 締年月度PA
     , ISNULL(勤怠実績締_社員.[処理中ﾌﾗｸﾞ], 0) AS 処理中ﾌﾗｸﾞ
     , ISNULL(勤怠実績締_ＰＡ.[処理中ﾌﾗｸﾞ], 0) AS 処理中ﾌﾗｸﾞPA
     , ISNULL(勤怠実績締_社員.[結果CD], 0) AS 結果CD
     , ISNULL(勤怠実績締_ＰＡ.[結果CD], 0) AS 結果CD_PA
     , CASE WHEN 勤怠実績締_社員.[更新日付] >= ISNULL(勤怠実績締_ＰＡ.[更新日付], '')
            THEN 勤怠実績締_社員.[ﾕｰｻﾞID]
            ELSE 勤怠実績締_ＰＡ.[ﾕｰｻﾞID]
       END AS ﾕｰｻﾞID
     , CASE WHEN 勤怠実績締_社員.[更新日付] >= ISNULL(勤怠実績締_ＰＡ.[更新日付], '')
            THEN 勤怠実績締_社員.[更新日付]
            ELSE 勤怠実績締_ＰＡ.[更新日付]
       END AS 更新日付
    FROM [M_店舗] WITH(NOLOCK)
    LEFT JOIN [B_勤怠実績締F2024] AS 勤怠実績締_社員 WITH(NOLOCK) 
       ON 勤怠実績締_社員.[企業CD] = [M_店舗].[企業CD]
      AND 勤怠実績締_社員.[FCｵｰﾅｰ企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]
      AND 勤怠実績締_社員.[従業員区分] = 0
    LEFT JOIN [B_勤怠実績締F2024] AS 勤怠実績締_ＰＡ WITH(NOLOCK)
       ON 勤怠実績締_ＰＡ.[企業CD] = [M_店舗].[企業CD]
      AND 勤怠実績締_ＰＡ.[FCｵｰﾅｰ企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]
      AND 勤怠実績締_ＰＡ.[従業員区分] = 1
    WHERE 勤怠実績締_社員.[企業CD] IS NOT NULL
       OR 勤怠実績締_ＰＡ.[企業CD] IS NOT NULL

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO