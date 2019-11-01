if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_勤怠データDL_シフトデータ]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VB_勤怠データDL_シフトデータ]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VB_勤怠データDL_シフトデータ]
 *  備考        : VTB_給与連携DL_シフトデータの勤怠DB版
 *              : ★メモ★
 *              : シフト対応までは、VTB_給与連携DL_シフトデータとほぼ同内容
 *              : ★注意事項★
 *              : このViewを改修する場合、以下のViewも併せて修正すること
 *              : ・[VB_勤怠データDL_シフトデータ_入力店舗]
 *              : 
 *  更新履歴    : Rev 18.11.19 No.17_088 勤怠大改修PJ_2次（s-682） 新規作成 by 吉村
 *              : 
 ************************************************************************/


    CREATE VIEW VB_勤怠データDL_シフトデータ
    
    AS
    
    SELECT
         [M_企業].[企業CD]
        ,[M_企業].[企業名称]
        ,[M_社員].[表示用社員CD] AS 社員CD
        ,ISNULL([M_社員].[氏名], '') AS 氏名
        ,[M_社員].[社員区分] AS 社員区分
        ,CASE [M_社員].[社員区分] WHEN 0 THEN '社員' WHEN 1 THEN 'パート' WHEN 2 THEN 'アルバイト' ELSE '' END AS 社員区分名
        ,ISNULL([M_社員].[入社年月日], '') AS 入社年月日
        ,ISNULL([M_社員].[退社年月日], '') AS 退社年月日
        ,[Z_年月日].[年月日]
        ,((DATEPART(w, CAST([Z_年月日].[年月日] AS DATETIME)) - 1) % 7) AS 曜日区分
        ,LEFT(DATENAME(w, CAST([Z_年月日].[年月日] AS DATETIME)), 1) AS 曜日
        ,CASE WHEN [Z_年月日].[休日区分] = 3 THEN 1 ELSE 0 END AS 祝日区分
        ,ISNULL([E_勤怠F].[店舗CD], 0) AS [店舗CD]
        ,ISNULL([M_店舗].[店舗名称], '') AS [店舗名称]
        ,ISNULL([E_勤怠F].[部署CD], 0) AS [部署CD]
        ,ISNULL([M_部署].[部署名称], '') AS [部署名称]
        ,ISNULL([E_勤怠F].[勤務区分], 2) AS 勤務区分
        ,ISNULL(勤務区分_企業別.[名称], 勤務区分_共通.[名称]) AS 勤務区分名称
        ,ISNULL([E_勤怠F].[出勤時間], '') AS [出勤時間]
        ,ISNULL([E_勤怠F].[退勤時間], '') AS [退勤時間]
        ,ISNULL([E_勤怠F].[休憩1開始時間], '') AS [休憩1開始時間]
        ,ISNULL([E_勤怠F].[休憩1終了時間], '') AS [休憩1終了時間]
        ,ISNULL([E_勤怠F].[休憩2開始時間], '') AS [休憩2開始時間]
        ,ISNULL([E_勤怠F].[休憩2終了時間], '') AS [休憩2終了時間]
        ,ISNULL([E_勤怠F].[休憩3開始時間], '') AS [休憩3開始時間]
        ,ISNULL([E_勤怠F].[休憩3終了時間], '') AS [休憩3終了時間]
        ,ISNULL([E_勤怠F].[実労働時間], 0) AS [実労働時間]
        ,ISNULL([E_勤怠F].[全休憩時間], 0) AS [全休憩時間]
        ,ISNULL([E_勤怠F].[残業時間], 0) AS [残業時間]
        ,CASE [VM_店舗別勤怠設定].[金額計算端数]
         WHEN 0 -- 切り上げ
         THEN CAST(CEILING(ISNULL(人員配置.人件費, 0) + ISNULL((CASE WHEN 月末人件費.[月度終了日] IS NULL THEN 日割人件費.[日割人件費] ELSE 月末人件費.[月末人件費] END), 0)) AS NUMERIC(19, 0))
         WHEN 1 -- 切り捨て
         THEN CAST(FLOOR(ISNULL(人員配置.人件費, 0) + ISNULL((CASE WHEN 月末人件費.[月度終了日] IS NULL THEN 日割人件費.[日割人件費] ELSE 月末人件費.[月末人件費] END), 0)) AS NUMERIC(19, 0))
         WHEN 2 -- 四捨五入
         THEN CAST(ROUND(ISNULL(人員配置.人件費, 0) + ISNULL((CASE WHEN 月末人件費.[月度終了日] IS NULL THEN 日割人件費.[日割人件費] ELSE 月末人件費.[月末人件費] END), 0), 0) AS NUMERIC(19, 0))
         END AS 人件費
        ,ISNULL(所属店舗.[店舗CD], 0) AS 所属店舗CD
        ,ISNULL(所属店舗.[店舗名称], '') AS 所属店舗名称
        ,ISNULL(所属店舗.[地区CD], 0) AS 地区CD
        ,ISNULL([M_地区].[地区名称], '') AS 地区名称
        ,ISNULL(所属店舗.[業態CD], 0) AS 業態CD
        ,ISNULL([M_業態].[業態名称], '') AS 業態名称
        ,ISNULL(所属部署.[部署CD], 0) AS 所属部署CD
        ,ISNULL(所属部署.[部署名称], '') AS 所属部署名称
        ,[M_社員].[給与区分]
        ,CASE [M_社員].[給与区分] WHEN 0 THEN '月給' WHEN 1 THEN '日給' WHEN 2 THEN '時給' ELSE '' END AS 給与区分名
        ,ISNULL([M_社員].[管理区分], 0) AS 管理区分
        ,ISNULL(管理区分1.[管理区分名称], '') AS 管理区分1名称
        ,ISNULL([M_社員].[管理区分2], 0) AS 管理区分2
        ,ISNULL(管理区分2.[管理区分名称], '') AS 管理区分2名称
        ,ISNULL([M_社員].[管理区分3], 0) AS 管理区分3
        ,ISNULL(管理区分3.[管理区分名称], '') AS 管理区分3名称
        ,[E_勤怠F].[ｼﾌﾄﾊﾟﾀｰﾝCD]
    FROM [M_社員] WITH(NOLOCK)
   CROSS JOIN [Z_年月日] WITH(NOLOCK)
   INNER JOIN [M_企業] WITH(NOLOCK)
      ON [M_企業].[企業CD] = [M_社員].[企業CD]
    LEFT JOIN [M_店舗]
      AS 所属店舗 WITH(NOLOCK)
      ON 所属店舗.[企業CD] = [M_社員].[企業CD]
     AND 所属店舗.[店舗CD] = CASE WHEN [Z_年月日].[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新店舗CD] ELSE [M_社員].[店舗CD] END
    LEFT JOIN [M_部署]
      AS 所属部署 WITH(NOLOCK)
      ON 所属部署.[企業CD] = [M_社員].[企業CD]
     AND 所属部署.[部署CD] = CASE WHEN [Z_年月日].[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新部署CD] ELSE [M_社員].[部署CD] END
    LEFT JOIN [M_地区] WITH(NOLOCK)
      ON [M_地区].[企業CD] = 所属店舗.[企業CD]
     AND [M_地区].[地区CD] = 所属店舗.[地区CD]
    LEFT JOIN [M_業態] WITH(NOLOCK)
      ON [M_業態].[企業CD] = 所属店舗.[企業CD]
     AND [M_業態].[業態CD] = 所属店舗.[業態CD]
    LEFT JOIN [M_管理区分]
      AS 管理区分1 WITH(NOLOCK)
      ON 管理区分1.[企業CD]     = [M_社員].[企業CD]
     AND 管理区分1.[管理区分CD] = [M_社員].[管理区分]
    LEFT JOIN [M_管理区分]
      AS 管理区分2 WITH(NOLOCK)
      ON 管理区分2.[企業CD]     = [M_社員].[企業CD]
     AND 管理区分2.[管理区分CD] = [M_社員].[管理区分2]
    LEFT JOIN [M_管理区分]
      AS 管理区分3 WITH(NOLOCK)
      ON 管理区分3.[企業CD]     = [M_社員].[企業CD]
     AND 管理区分3.[管理区分CD] = [M_社員].[管理区分3]
    -- E_勤怠F関連テーブル
    LEFT JOIN [E_勤怠F] WITH(NOLOCK)
      ON [E_勤怠F].[企業CD] = [M_企業].[企業CD]
     AND [E_勤怠F].[社員CD] = [M_社員].[社員CD]
     AND [E_勤怠F].[年月日] = [Z_年月日].[年月日]
    LEFT JOIN [M_店舗] WITH(NOLOCK)
      ON [M_店舗].[企業CD] = [E_勤怠F].[企業CD]
     AND [M_店舗].[店舗CD] = [E_勤怠F].[店舗CD]
    LEFT JOIN [M_部署] WITH(NOLOCK)
      ON [M_部署].[企業CD] = [E_勤怠F].[企業CD]
     AND [M_部署].[部署CD] = [E_勤怠F].[部署CD]
    LEFT JOIN [M_企業修正]
      AS FC判定用企業修正 WITH(NOLOCK)
      ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]
     AND FC判定用企業修正.FC店舗設定 = 1
    LEFT JOIN [M_勤怠基本勤務区分設定]
      AS 勤務区分_企業別 WITH(NOLOCK)
      ON 勤務区分_企業別.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [E_勤怠F].[企業CD])
     AND 勤務区分_企業別.[区分]   = [E_勤怠F].[勤務区分]
    LEFT JOIN [M_勤怠基本勤務区分設定]
      AS 勤務区分_共通 WITH(NOLOCK)
      ON 勤務区分_共通.[企業CD] = 0
     AND 勤務区分_共通.[区分]   = ISNULL([E_勤怠F].[勤務区分], 2)
    -- 人件費算出用
    LEFT JOIN
        (SELECT
             [企業CD]
            ,[社員CD]
            ,[年月日]
            ,SUM([人件費]) AS 人件費
            ,SUM([労働時間]) AS 労働時間
         FROM [E_人員配置F] WITH(NOLOCK)
         GROUP BY
              [企業CD]
             ,[社員CD]
             ,[年月日]
        )
         AS 人員配置
         ON 人員配置.[企業CD] = [E_勤怠F].[企業CD]
        AND 人員配置.[社員CD] = [E_勤怠F].[社員CD]
        AND 人員配置.[年月日] = [E_勤怠F].[年月日]
    LEFT JOIN [E_月給人件費F]
         AS 月末人件費 WITH(NOLOCK)
         ON 月末人件費.[企業CD] = [E_勤怠F].[企業CD]
        AND 月末人件費.[社員CD] = [E_勤怠F].[社員CD]
        AND 月末人件費.[実績月末日] = [E_勤怠F].[年月日]
    LEFT JOIN [E_月給人件費F]
         AS 日割人件費 WITH(NOLOCK)
         ON 日割人件費.[企業CD] = [E_勤怠F].[企業CD]
        AND 日割人件費.[社員CD] = [E_勤怠F].[社員CD]
        AND 日割人件費.[月度開始日] <= [E_勤怠F].[年月日]
        AND 日割人件費.[月度終了日] >= [E_勤怠F].[年月日]
    LEFT JOIN [VM_店舗別勤怠設定] WITH(NOLOCK)
         ON [VM_店舗別勤怠設定].[企業CD] = [E_勤怠F].[企業CD]
        AND [VM_店舗別勤怠設定].[店舗CD] = [E_勤怠F].[店舗CD]

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

