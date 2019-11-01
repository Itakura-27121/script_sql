if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VTB_給与連携DL_勤怠公休含む]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VTB_給与連携DL_勤怠公休含む]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--*************************************************************
--****** オブジェクト : ビュー [toho].[VTB_給与連携DL_勤怠公休含む]
--****** 更新履歴     : Rev 12.12.11  新規作成(「VTB_給与連携DL_勤怠(Rev 12.10.24)」から作成※ｺﾒﾝﾄ削除) by 高木
--****** 更新履歴     : Rev 12.12.20 項目に"入社年月日"を追加 by 神田
--****** 更新履歴     : Rev 13.2.5   VM_勤怠基本勤務区分設定を回避 by 吉村
--****** 更新履歴     : Rev 13.4.10  [休出深夜残業時間]の追加 by 吉村
--****** 更新履歴     : Rev 13.10.18 [応援実労働時間]～[応援残業時間]の追加 by 吉村
--****** 更新履歴     : Rev 14.5.7  [休出残業時間]の追加 by 高木
--****** 更新履歴     : Rev 14.8.6  [ｶｳﾝﾄ金額合計]の追加 by 内田
--****** 更新履歴     : Rev 18.2.2   No.17_070  勤怠データダウンロードの検索条件追加（s-762） by 藤本
--*************************************************************
--****** 注意事項     : このViewを改修する場合、以下のViewも併せて修正すること
--******              : ・VTB_給与連携DL_勤怠公休含む_入力店舗
--*************************************************************

CREATE VIEW VTB_給与連携DL_勤怠公休含む

AS

SELECT [M_企業].[企業CD]
      ,[M_企業].[企業名称]
      ,[M_社員].[社員CD]
      ,ISNULL([M_社員].[氏名], '') AS 氏名
      ,[M_社員].[社員区分] AS 社員区分
      ,CASE [M_社員].[社員区分] WHEN 0 THEN '社員' WHEN 1 THEN 'パート' WHEN 2 THEN 'アルバイト' ELSE '' END AS 社員区分名
      ,ISNULL([M_社員].[入社年月日], '') AS 入社年月日
      ,ISNULL([M_社員].[退社年月日], '') AS 退社年月日
      ,[Z_年月日].[年月日]
      ,((DATEPART(w, CAST([Z_年月日].[年月日] AS DATETIME)) - 1) % 7) AS 曜日区分
      ,LEFT(DATENAME(w, CAST([Z_年月日].[年月日] AS DATETIME)), 1) AS 曜日
      ,CASE WHEN EXISTS (SELECT * FROM [M_祝祭日] WHERE [M_祝祭日].[年月日] = [Z_年月日].[年月日]) THEN 1 ELSE 0 END AS 祝日区分
      ,ISNULL([B_勤怠F].[店舗CD], CASE WHEN [Z_年月日].[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新店舗CD] ELSE [M_社員].[店舗CD] END) AS [店舗CD]
      ,ISNULL([M_店舗].[店舗名称], ISNULL(所属店舗.[店舗名称], '')) AS [店舗名称]
/*      ,ISNULL([B_勤怠F].[店舗CD], 0) AS [店舗CD]
      ,ISNULL([M_店舗].[店舗名称], '') AS [店舗名称]*/
      ,ISNULL([B_勤怠F].[部署CD], CASE WHEN [Z_年月日].[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新部署CD] ELSE [M_社員].[部署CD] END) AS [部署CD]
      ,ISNULL([M_部署].[部署名称], ISNULL(所属部署.[部署名称], '')) AS [部署名称]
/*      ,ISNULL([B_勤怠F].[部署CD], 0) AS [部署CD]
      ,ISNULL([M_部署].[部署名称], '') AS [部署名称]*/
      ,ISNULL([B_勤怠F].[勤務区分], 2) AS 勤務区分
      ,ISNULL(WK_勤務区分_企業別.[名称], WK_勤務区分_共通.[名称]) AS 勤務区分名称
      ,ISNULL(ISNULL(WK_勤務区分_企業別.[種別],WK_勤務区分_共通.[種別]), 1) AS 勤務種別
      ,ISNULL([B_勤怠F].[打刻出勤時間], '') AS [打刻出勤時間]
      ,ISNULL([B_勤怠F].[打刻退勤時間], '') AS [打刻退勤時間]
      ,ISNULL([B_勤怠F].[打刻休憩1開始時間], '') AS [打刻休憩1開始時間]
      ,ISNULL([B_勤怠F].[打刻休憩1終了時間], '') AS [打刻休憩1終了時間]
      ,ISNULL([B_勤怠F].[打刻休憩2開始時間], '') AS [打刻休憩2開始時間]
      ,ISNULL([B_勤怠F].[打刻休憩2終了時間], '') AS [打刻休憩2終了時間]
      ,ISNULL([B_勤怠F].[打刻休憩3開始時間], '') AS [打刻休憩3開始時間]
      ,ISNULL([B_勤怠F].[打刻休憩3終了時間], '') AS [打刻休憩3終了時間]
      ,ISNULL([B_勤怠F].[出勤時間], '') AS [出勤時間]
      ,ISNULL([B_勤怠F].[退勤時間], '') AS [退勤時間]
      ,ISNULL([B_勤怠F].[休憩1開始時間], '') AS [休憩1開始時間]
      ,ISNULL([B_勤怠F].[休憩1終了時間], '') AS [休憩1終了時間]
      ,ISNULL([B_勤怠F].[休憩2開始時間], '') AS [休憩2開始時間]
      ,ISNULL([B_勤怠F].[休憩2終了時間], '') AS [休憩2終了時間]
      ,ISNULL([B_勤怠F].[休憩3開始時間], '') AS [休憩3開始時間]
      ,ISNULL([B_勤怠F].[休憩3終了時間], '') AS [休憩3終了時間]
      ,ISNULL([B_勤怠F].[実労働時間], 0) AS [実労働時間]
      ,ISNULL([B_勤怠F].[単価1時間], 0) AS [単価1時間]
      ,ISNULL([B_勤怠F].[単価2時間], 0) AS [単価2時間]
      ,ISNULL([B_勤怠F].[単価3時間], 0) AS [単価3時間]
      ,ISNULL([B_勤怠F].[単価4時間], 0) AS [単価4時間]
      ,ISNULL([B_勤怠F].[休憩1時間], 0) AS [休憩1時間]
      ,ISNULL([B_勤怠F].[休憩2時間], 0) AS [休憩2時間]
      ,ISNULL([B_勤怠F].[休憩3時間], 0) AS [休憩3時間]
      ,ISNULL([B_勤怠F].[残業時間], 0) AS [残業時間]
      ,ISNULL([B_勤怠F].[単価1残業時間], 0) AS [単価1残業時間]
      ,ISNULL([B_勤怠F].[単価2残業時間], 0) AS [単価2残業時間]
      ,ISNULL([B_勤怠F].[単価3残業時間], 0) AS [単価3残業時間]
      ,ISNULL([B_勤怠F].[単価4残業時間], 0) AS [単価4残業時間]
      ,ISNULL([B_勤怠F].[普通残業時間], 0) AS [普通残業時間]
      ,ISNULL([B_勤怠F].[深夜時間], 0) AS [深夜時間]
      ,ISNULL([B_勤怠F].[深夜残業時間], 0) AS [深夜残業時間]
      ,ISNULL(CASE WHEN ISNULL([B_勤怠F].[勤務区分], 2) = 1 THEN [B_勤怠F].[深夜残業時間] ELSE 0 END, 0) AS [休出深夜残業時間]
      ,ISNULL(CASE WHEN ISNULL([B_勤怠F].[勤務区分], 2) = 1 THEN [B_勤怠F].[残業時間] ELSE 0 END, 0) AS [休出残業時間]
--      ,ISNULL([B_勤怠F].[休出残業時間], 0) AS [休出残業時間]
      ,ISNULL([B_勤怠F].[早出時間], 0) AS [早出時間]
      ,ISNULL([B_勤怠F].[遅刻時間], 0) AS [遅刻時間]
      ,ISNULL([B_勤怠F].[早退時間], 0) AS [早退時間]
      ,ISNULL([B_勤怠F].[入力店舗CD], 0) AS [入力店舗CD]
      ,ISNULL([B_勤怠F].[応援ﾌﾗｸﾞ], 0) AS [応援ﾌﾗｸﾞ]
      ,ISNULL([B_勤怠F].[人件費], 0) AS [人件費]
      ,ISNULL([B_勤怠F].[ｶｳﾝﾄ1], 0) AS [ｶｳﾝﾄ1]
      ,ISNULL([B_勤怠F].[ｶｳﾝﾄ2], 0) AS [ｶｳﾝﾄ2]
      ,ISNULL([B_勤怠F].[ｶｳﾝﾄ3], 0) AS [ｶｳﾝﾄ3]
      ,ISNULL([B_勤怠F].[備考], '') AS [備考]
      ,ISNULL([B_勤怠F].[更新日付], '') AS [更新日付]
      ,IsNull([B_勤怠ｻﾌﾞF].[交通費], 0) As 交通費
      ,IsNull([B_勤怠ｻﾌﾞF].[交通費ｻﾌﾞ], 0) AS 交通費ｻﾌﾞ
      ,IsNull([B_勤怠ｻﾌﾞF].[ｶｳﾝﾄ金額1], 0) AS ｶｳﾝﾄ金額1
      ,IsNull([B_勤怠ｻﾌﾞF].[ｶｳﾝﾄ金額2], 0) AS ｶｳﾝﾄ金額2
      ,IsNull([B_勤怠ｻﾌﾞF].[ｶｳﾝﾄ金額3], 0) AS ｶｳﾝﾄ金額3
      ,(IsNull([B_勤怠ｻﾌﾞF].[ｶｳﾝﾄ金額1], 0) + IsNull([B_勤怠ｻﾌﾞF].[ｶｳﾝﾄ金額2], 0) + IsNull([B_勤怠ｻﾌﾞF].[ｶｳﾝﾄ金額3], 0)) AS ｶｳﾝﾄ金額合計
      ,IsNull([B_勤怠ｻﾌﾞF].[月給人件費], 0) AS 月給人件費
      ,(IsNull([B_勤怠F].[人件費], 0) + IsNull([B_勤怠ｻﾌﾞF].[月給人件費], 0)) AS 支給額
      ,(IsNull([B_勤怠F].[人件費], 0) + IsNull([B_勤怠ｻﾌﾞF].[月給人件費], 0) + IsNull([B_勤怠ｻﾌﾞF].[交通費], 0)) AS 支給総額
      ,CASE ISNULL([B_勤怠F].[勤務区分], 2) WHEN 0 THEN 1 ELSE 0 END AS 通常回数
      ,CASE ISNULL([B_勤怠F].[勤務区分], 2) WHEN 1 THEN 1 ELSE 0 END AS 休出回数
      ,CASE WHEN IsNull(WK_勤務区分_企業別.種別, IsNull(WK_勤務区分_共通.種別, 0)) = 0 THEN 1 ELSE 0 END AS 出勤回数
      ,CASE ISNULL([B_勤怠F].[勤務区分], 2) WHEN 2 THEN 1 ELSE 0 END AS 公休回数
      ,CASE ISNULL([B_勤怠F].[勤務区分], 2) WHEN 3 THEN 1 ELSE 0 END AS 有休回数
      ,CASE ISNULL([B_勤怠F].[勤務区分], 2) WHEN 4 THEN 1 ELSE 0 END AS 代休回数
      ,CASE ISNULL([B_勤怠F].[勤務区分], 2) WHEN 5 THEN 1 ELSE 0 END AS 欠勤回数
      ,CASE ISNULL([B_勤怠F].[勤務区分], 2) WHEN 6 THEN 1 ELSE 0 END AS 忌引回数
      ,CASE ISNULL([B_勤怠F].[勤務区分], 2) WHEN 7 THEN 1 ELSE 0 END AS 勤務区分7回数
      ,CASE ISNULL([B_勤怠F].[勤務区分], 2) WHEN 8 THEN 1 ELSE 0 END AS 勤務区分8回数
      ,CASE ISNULL([B_勤怠F].[勤務区分], 2) WHEN 9 THEN 1 ELSE 0 END AS 勤務区分9回数
      ,ISNULL(WK_応援集計.応援回数, 0) AS 応援回数
      ,ISNULL(WK_応援集計.応援実労働時間, 0) AS 応援実労働時間
      ,ISNULL(WK_応援集計.応援単価1時間, 0) AS 応援単価1時間
      ,ISNULL(WK_応援集計.応援単価2時間, 0) AS 応援単価2時間
      ,ISNULL(WK_応援集計.応援単価3時間, 0) AS 応援単価3時間
      ,ISNULL(WK_応援集計.応援単価4時間, 0) AS 応援単価4時間
      ,ISNULL(WK_応援集計.応援残業時間, 0) AS 応援残業時間
      ,CASE WHEN [B_勤怠F].[年月日] >= [M_社員].[新単価開始日] THEN [M_社員].[新基本単価] ELSE [M_社員].[基本単価] END AS 基本単価
      ,CASE WHEN [B_勤怠F].[年月日] >= [M_社員].[新単価開始日] THEN [M_社員].[新日給] ELSE [M_社員].[日給] END AS 日給
      ,CASE WHEN [B_勤怠F].[年月日] >= [M_社員].[新単価開始日] THEN [M_社員].[新月給] ELSE [M_社員].[月給] END AS 月給
      ,CASE [M_社員].[給与区分]
            WHEN 0 THEN CASE WHEN [B_勤怠F].[年月日] >= [M_社員].[新単価開始日] THEN [M_社員].[新月給] ELSE [M_社員].[月給] END
            WHEN 1 THEN CASE WHEN [B_勤怠F].[年月日] >= [M_社員].[新単価開始日] THEN [M_社員].[新日給] ELSE [M_社員].[日給] END
            WHEN 2 THEN CASE WHEN [B_勤怠F].[年月日] >= [M_社員].[新単価開始日] THEN [M_社員].[新基本単価] ELSE [M_社員].[基本単価] END
            ELSE NULL
       END AS 給与額
      ,0 AS 単価1金額
      ,0 AS 単価2金額
      ,0 AS 単価3金額
      ,0 AS 単価4金額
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
  FROM [M_社員]
  CROSS JOIN [Z_年月日]
  LEFT JOIN [M_企業]
    ON [M_企業].[企業CD] = [M_社員].[企業CD]
  LEFT JOIN [M_店舗] AS 所属店舗
    ON 所属店舗.[企業CD] = [M_社員].[企業CD]
   AND 所属店舗.[店舗CD] = CASE WHEN [Z_年月日].[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新店舗CD] ELSE [M_社員].[店舗CD] END
  LEFT JOIN [M_部署] AS 所属部署
    ON 所属部署.[企業CD] = [M_社員].[企業CD]
   AND 所属部署.[部署CD] = CASE WHEN [Z_年月日].[年月日] >= [M_社員].[新店舗開始日] THEN [M_社員].[新部署CD] ELSE [M_社員].[部署CD] END
  LEFT JOIN [M_地区]
    ON [M_地区].[企業CD] = 所属店舗.[企業CD]
   AND [M_地区].[地区CD] = 所属店舗.[地区CD]
  LEFT JOIN [M_業態]
    ON [M_業態].[企業CD] = 所属店舗.[企業CD]
   AND [M_業態].[業態CD] = 所属店舗.[業態CD]
  LEFT JOIN [M_管理区分] AS 管理区分1
    ON 管理区分1.[企業CD]     = M_社員.[企業CD]
   AND 管理区分1.[管理区分CD] = M_社員.[管理区分]
  LEFT JOIN [M_管理区分] AS 管理区分2
    ON 管理区分2.[企業CD]     = M_社員.[企業CD]
   AND 管理区分2.[管理区分CD] = M_社員.[管理区分2]
  LEFT JOIN [M_管理区分] AS 管理区分3
    ON 管理区分3.[企業CD]     = M_社員.[企業CD]
   AND 管理区分3.[管理区分CD] = M_社員.[管理区分3]
  -- B_勤怠F関連テーブル
  LEFT JOIN [B_勤怠F]
    ON [B_勤怠F].[企業CD] = [M_企業].[企業CD]
   AND [B_勤怠F].[社員CD] = [M_社員].[社員CD]
   AND [B_勤怠F].[年月日] = [Z_年月日].[年月日]
  LEFT JOIN [B_勤怠ｻﾌﾞF]
    ON [B_勤怠ｻﾌﾞF].[企業CD] = [B_勤怠F].[企業CD]
   AND [B_勤怠ｻﾌﾞF].[社員CD] = [B_勤怠F].[社員CD]
   AND [B_勤怠ｻﾌﾞF].[年月日] = [B_勤怠F].[年月日]
  LEFT JOIN [M_店舗]
    ON [M_店舗].[企業CD] = [B_勤怠F].[企業CD]
   AND [M_店舗].[店舗CD] = [B_勤怠F].[店舗CD]
  LEFT JOIN [M_部署]
    ON [M_部署].[企業CD] = [B_勤怠F].[企業CD]
   AND [M_部署].[部署CD] = [B_勤怠F].[部署CD]
  LEFT JOIN [M_企業修正] AS FC判定用企業修正
    ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]
   AND FC判定用企業修正.FC店舗設定 = 1
  LEFT JOIN [M_勤怠基本勤務区分設定] AS WK_勤務区分_企業別
    ON WK_勤務区分_企業別.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
   AND WK_勤務区分_企業別.[区分]   = [B_勤怠F].[勤務区分]
  LEFT JOIN [M_勤怠基本勤務区分設定] AS WK_勤務区分_共通
    ON WK_勤務区分_共通.[企業CD] = 0
   AND WK_勤務区分_共通.[区分]   = ISNULL([B_勤怠F].[勤務区分], 2)
  LEFT JOIN
  (SELECT
    [企業CD]
   ,[社員CD]
   ,[年月日]
   ,COUNT(*) AS 応援回数
   ,SUM([実労働時間]) AS 応援実労働時間
   ,SUM([単価1時間]) AS 応援単価1時間
   ,SUM([単価2時間]) AS 応援単価2時間
   ,SUM([単価3時間]) AS 応援単価3時間
   ,SUM([単価4時間]) AS 応援単価4時間
   ,SUM([残業時間]) AS 応援残業時間
    FROM [B_応援F]
   GROUP BY [企業CD], [社員CD], [年月日]
  ) WK_応援集計
    ON WK_応援集計.[企業CD] = [B_勤怠F].[企業CD]
   AND WK_応援集計.[社員CD] = [B_勤怠F].[社員CD]
   AND WK_応援集計.[年月日] = [B_勤怠F].[年月日]
  LEFT JOIN
  (SELECT
    [M_店舗].[企業CD] AS 企業CD
   ,[M_店舗].[店舗CD] AS 店舗CD
   ,[M_店舗].[業態CD] AS 業態CD
   ,M_単価時間_企業.[企業CD] AS 企業_企業CD
   ,M_単価時間_企業.[単価1UP設定] AS 企業_単価1UP設定, M_単価時間_企業.[単価1UP設定区分] AS 企業_単価1UP設定区分
   ,M_単価時間_企業.[単価2UP設定] AS 企業_単価2UP設定, M_単価時間_企業.[単価2UP設定区分] AS 企業_単価2UP設定区分
   ,M_単価時間_企業.[単価3UP設定] AS 企業_単価3UP設定, M_単価時間_企業.[単価3UP設定区分] AS 企業_単価3UP設定区分
   ,M_単価時間_企業.[単価4UP設定] AS 企業_単価4UP設定, M_単価時間_企業.[単価4UP設定区分] AS 企業_単価4UP設定区分
   ,M_単価時間_業態.[企業CD] AS 業態_企業CD
   ,M_単価時間_業態.[単価1UP設定] AS 業態_単価1UP設定, M_単価時間_業態.[単価1UP設定区分] AS 業態_単価1UP設定区分
   ,M_単価時間_業態.[単価2UP設定] AS 業態_単価2UP設定, M_単価時間_業態.[単価2UP設定区分] AS 業態_単価2UP設定区分
   ,M_単価時間_業態.[単価3UP設定] AS 業態_単価3UP設定, M_単価時間_業態.[単価3UP設定区分] AS 業態_単価3UP設定区分
   ,M_単価時間_業態.[単価4UP設定] AS 業態_単価4UP設定, M_単価時間_業態.[単価4UP設定区分] AS 業態_単価4UP設定区分
   ,M_単価時間_店舗.[企業CD] AS 店舗_企業CD
   ,M_単価時間_店舗.[単価1UP設定] AS 店舗_単価1UP設定, M_単価時間_店舗.[単価1UP設定区分] AS 店舗_単価1UP設定区分
   ,M_単価時間_店舗.[単価2UP設定] AS 店舗_単価2UP設定, M_単価時間_店舗.[単価2UP設定区分] AS 店舗_単価2UP設定区分
   ,M_単価時間_店舗.[単価3UP設定] AS 店舗_単価3UP設定, M_単価時間_店舗.[単価3UP設定区分] AS 店舗_単価3UP設定区分
   ,M_単価時間_店舗.[単価4UP設定] AS 店舗_単価4UP設定, M_単価時間_店舗.[単価4UP設定区分] AS 店舗_単価4UP設定区分
   FROM [M_店舗]
   LEFT JOIN (SELECT * FROM [M_単価時間設定] WHERE [業態CD]=0 AND [店舗CD]=0 AND [適用区分]=0) AS M_単価時間_企業
     ON [M_店舗].[企業CD] = M_単価時間_企業.[企業CD]
   LEFT JOIN (SELECT * FROM [M_単価時間設定] WHERE [業態CD]<>0 AND [店舗CD]=0 AND [適用区分]=0) AS M_単価時間_業態
     ON [M_店舗].[企業CD] = M_単価時間_業態.[企業CD]
    AND [M_店舗].[業態CD] = M_単価時間_業態.[業態CD]
   LEFT JOIN (SELECT * FROM [M_単価時間設定] WHERE [店舗CD]<>0  AND [適用区分]=0) AS M_単価時間_店舗
     ON [M_店舗].[企業CD] = M_単価時間_店舗.[企業CD]
    AND [M_店舗].[店舗CD] = M_単価時間_店舗.[店舗CD]
  ) M_単価時間
    ON M_単価時間.企業CD = [B_勤怠F].[企業CD]
   AND M_単価時間.店舗CD = [B_勤怠F].[店舗CD]


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO


