if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VTB_給与連携DL_勤怠集計_全適用区分]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VTB_給与連携DL_勤怠集計_全適用区分]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--*************************************************************
--****** オブジェクト : [VTB_給与連携DL_勤怠集計_全適用区分]
--****** 更新履歴     : Rev 14.12.5  新規作成(「VTB_給与連携DL_勤怠集計(Rev 14.8.6)」から作成) by 内田
--******              : Rev 15.2.20  計算式の結果が0になる不具合の対応（全項目にIsNullを付加） by 高木
--******              : Rev 16.10.24 No.16_018 アマノタイムプロ連携(#240) by 藤本
--******              : Rev 17.5.22  No.17_027 勤怠データダウンロード項目の追加（s-713）「休出深夜時間」追加 by 高木
--*************************************************************

CREATE VIEW VTB_給与連携DL_勤怠集計_全適用区分

AS

SELECT WK_勤怠締集計_MST.SESSIONID
      ,WK_勤怠締集計_MST.[作成日時]
      ,WK_勤怠締集計_MST.[サーバー名]
      ,WK_勤怠締集計_MST.[企業CD]
      ,[M_企業].[企業名称]
      ,LEFT(WK_勤怠締集計_MST.[年月],4) + RIGHT(WK_勤怠締集計_MST.[年月],2) AS 年月YYYYMM
      ,WK_勤怠締集計_MST.[年月]
      ,WK_勤怠締集計_MST.[社員CD]
      ,WK_勤怠締集計_MST.[社員区分]
      ,CASE WK_勤怠締集計_MST.[社員区分] WHEN 0 THEN '社員' WHEN 1 THEN 'パート' WHEN 2 THEN 'アルバイト' ELSE '' END AS 社員区分名
      ,WK_勤怠締集計_MST.[氏名]
      ,[M_社員].[入社年月日]
      ,[M_社員].[退社年月日]
--基本
      ,'基本' AS [適用区分_基本]
      ,IsNull(WK_勤怠締集計_基本.[区分0件数], 0) AS 通常回数_基本
      ,IsNull(WK_勤怠締集計_基本.[区分0時間], 0) AS 通常時間_基本
      ,IsNull(WK_勤怠締集計_基本.[区分1件数], 0) AS 休出回数_基本
      ,IsNull(WK_勤怠締集計_基本.[区分1時間], 0) AS 休出時間_基本
      ,IsNull(WK_勤怠締集計_基本.[区分2件数], 0) AS 公休回数_基本
      ,IsNull(WK_勤怠締集計_基本.[区分2時間], 0) AS 公休時間_基本
      ,IsNull(WK_勤怠締集計_基本.[区分3件数], 0) AS 有休回数_基本
      ,IsNull(WK_勤怠締集計_基本.[区分3時間], 0) AS 有休時間_基本
      ,IsNull(WK_勤怠締集計_基本.[区分4件数], 0) AS 代休回数_基本
      ,IsNull(WK_勤怠締集計_基本.[区分4時間], 0) AS 代休時間_基本
      ,IsNull(WK_勤怠締集計_基本.[区分5件数], 0) AS 欠勤回数_基本
      ,IsNull(WK_勤怠締集計_基本.[区分5時間], 0) AS 欠勤時間_基本
      ,IsNull(WK_勤怠締集計_基本.[区分6件数], 0) AS 忌引回数_基本
      ,IsNull(WK_勤怠締集計_基本.[区分6時間], 0) AS 忌引時間_基本
      ,IsNull(WK_勤怠締集計_基本.[区分7件数], 0) AS 勤務区分7回数_基本
      ,IsNull(WK_勤怠締集計_基本.[区分7時間], 0) AS 勤務区分7時間_基本
      ,IsNull(WK_勤怠締集計_基本.[区分8件数], 0) AS 勤務区分8回数_基本
      ,IsNull(WK_勤怠締集計_基本.[区分8時間], 0) AS 勤務区分8時間_基本
      ,IsNull(WK_勤怠締集計_基本.[区分9件数], 0) AS 勤務区分9回数_基本
      ,IsNull(WK_勤怠締集計_基本.[区分9時間], 0) AS 勤務区分9時間_基本
      ,IsNull(WK_勤怠締集計_基本.[区分0件数] + WK_勤怠締集計_基本.[区分1件数]
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN WK_勤怠締集計_基本.[区分7件数] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN WK_勤怠締集計_基本.[区分8件数] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN WK_勤怠締集計_基本.[区分9件数] ELSE 0 END, 0) AS 出勤回数_基本
      ,IsNull(WK_勤怠締集計_基本.[区分0時間] + WK_勤怠締集計_基本.[区分1時間]
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN WK_勤怠締集計_基本.[区分7時間] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN WK_勤怠締集計_基本.[区分8時間] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN WK_勤怠締集計_基本.[区分9時間] ELSE 0 END, 0) AS 出勤時間_基本
      ,IsNull(WK_勤怠締集計_基本.[実労働時間], 0) AS 実労働時間_基本
      ,IsNull(WK_勤怠締集計_基本.[実労働時間] - WK_勤怠締集計_基本.[残業時間], 0) AS 通常労働時間_基本
      ,IsNull(WK_勤怠締集計_基本.[単価1時間], 0) AS 単価1時間_基本
      ,IsNull(WK_勤怠締集計_基本.[単価2時間], 0) AS 単価2時間_基本
      ,IsNull(WK_勤怠締集計_基本.[単価3時間], 0) AS 単価3時間_基本
      ,IsNull(WK_勤怠締集計_基本.[単価4時間], 0) AS 単価4時間_基本
      ,IsNull(WK_勤怠締集計_基本.[単価1金額], 0) AS 単価1金額_基本
      ,IsNull(WK_勤怠締集計_基本.[単価2金額], 0) AS 単価2金額_基本
      ,IsNull(WK_勤怠締集計_基本.[単価3金額], 0) AS 単価3金額_基本
      ,IsNull(WK_勤怠締集計_基本.[単価4金額], 0) AS 単価4金額_基本
      ,IsNull(WK_勤怠締集計_基本.[残業金額], 0) AS 残業金額_基本
      ,IsNull(WK_勤怠締集計_基本.[休憩1時間], 0) AS 休憩1時間_基本
      ,IsNull(WK_勤怠締集計_基本.[休憩2時間], 0) AS 休憩2時間_基本
      ,IsNull(WK_勤怠締集計_基本.[休憩3時間], 0) AS 休憩3時間_基本
      ,IsNull(WK_勤怠締集計_基本.[残業時間], 0) AS 残業時間_基本
      ,IsNull(WK_勤怠締集計_基本.[普通残業時間], 0) AS 普通残業時間_基本
      ,IsNull(WK_勤怠締集計_基本.[単価1残業時間], 0) AS 単価1残業時間_基本
      ,IsNull(WK_勤怠締集計_基本.[単価2残業時間], 0) AS 単価2残業時間_基本
      ,IsNull(WK_勤怠締集計_基本.[単価3残業時間], 0) AS 単価3残業時間_基本
      ,IsNull(WK_勤怠締集計_基本.[単価4残業時間], 0) AS 単価4残業時間_基本
      ,IsNull(WK_勤怠締集計_基本.[深夜時間], 0) AS 深夜時間_基本
      ,IsNull(WK_勤怠締集計_基本.[深夜残業時間], 0) AS 深夜残業時間_基本
      ,ISNULL(WK_勤怠締集計_基本.[休出深夜時間], 0) AS 休出深夜時間_基本
      ,ISNULL(WK_勤怠締集計_基本.[休出深夜残業時間], 0) AS 休出深夜残業時間_基本
      ,ISNULL(WK_勤怠締集計_基本.[休出残業時間], 0) AS 休出残業時間_基本
      ,IsNull(WK_勤怠締集計_基本.[早出時間], 0) AS 早出時間_基本
      ,IsNull(WK_勤怠締集計_基本.[遅刻時間], 0) AS 遅刻時間_基本
      ,IsNull(WK_勤怠締集計_基本.[早退時間], 0) AS 早退時間_基本
      ,IsNull(WK_勤怠締集計_基本.[人件費], 0) AS 人件費_基本
      ,IsNull(WK_勤怠締集計_基本.[人件費累計], 0) AS 人件費累計_基本
      ,IsNull(WK_勤怠締集計_基本.[基本単価], 0) AS 基本単価_基本
      ,IsNull(WK_勤怠締集計_基本.[単価1], 0) AS 単価1_基本
      ,IsNull(WK_勤怠締集計_基本.[単価2], 0) AS 単価2_基本
      ,IsNull(WK_勤怠締集計_基本.[単価3], 0) AS 単価3_基本
      ,IsNull(WK_勤怠締集計_基本.[単価4], 0) AS 単価4_基本
      ,IsNull(WK_勤怠締集計_基本.[新単価開始日], 0) AS 新単価開始日_基本
      ,IsNull(WK_勤怠締集計_基本.[新基本単価], 0) AS 新基本単価_基本
      ,IsNull(WK_勤怠締集計_基本.[新単価1], 0) AS 新単価1_基本
      ,IsNull(WK_勤怠締集計_基本.[新単価2], 0) AS 新単価2_基本
      ,IsNull(WK_勤怠締集計_基本.[新単価3], 0) AS 新単価3_基本
      ,IsNull(WK_勤怠締集計_基本.[新単価4], 0) AS 新単価4_基本
      ,IsNull(WK_勤怠締集計_基本.[ﾏｽﾀ日給], 0) AS ﾏｽﾀ日給_基本
      ,IsNull(WK_勤怠締集計_基本.[ﾏｽﾀ基本単価], 0) AS ﾏｽﾀ基本単価_基本
      ,IsNull(WK_勤怠締集計_基本.[ﾏｽﾀ単価UP適用区分], 0) AS ﾏｽﾀ単価UP適用区分_基本
      ,IsNull(WK_勤怠締集計_基本.[ﾏｽﾀ単価1], 0) AS ﾏｽﾀ単価1_基本
      ,IsNull(WK_勤怠締集計_基本.[ﾏｽﾀ単価2], 0) AS ﾏｽﾀ単価2_基本
      ,IsNull(WK_勤怠締集計_基本.[ﾏｽﾀ単価3], 0) AS ﾏｽﾀ単価3_基本
      ,IsNull(WK_勤怠締集計_基本.[ﾏｽﾀ単価4], 0) AS ﾏｽﾀ単価4_基本
      ,IsNull(WK_勤怠締集計_基本.[ﾏｽﾀ新日給], 0) AS ﾏｽﾀ新日給_基本
      ,IsNull(WK_勤怠締集計_基本.[ﾏｽﾀ新基本単価], 0) AS ﾏｽﾀ新基本単価_基本
      ,IsNull(WK_勤怠締集計_基本.[ﾏｽﾀ新単価UP適用区分], 0) AS ﾏｽﾀ新単価UP適用区分_基本
      ,IsNull(WK_勤怠締集計_基本.[ﾏｽﾀ新単価1], 0) AS ﾏｽﾀ新単価1_基本
      ,IsNull(WK_勤怠締集計_基本.[ﾏｽﾀ新単価2], 0) AS ﾏｽﾀ新単価2_基本
      ,IsNull(WK_勤怠締集計_基本.[ﾏｽﾀ新単価3], 0) AS ﾏｽﾀ新単価3_基本
      ,IsNull(WK_勤怠締集計_基本.[ﾏｽﾀ新単価4], 0) AS ﾏｽﾀ新単価4_基本
      ,IsNull(WK_勤怠締集計_基本.[ｶｳﾝﾄ1], 0) AS ｶｳﾝﾄ1_基本
      ,IsNull(WK_勤怠締集計_基本.[ｶｳﾝﾄ2], 0) AS ｶｳﾝﾄ2_基本
      ,IsNull(WK_勤怠締集計_基本.[ｶｳﾝﾄ3], 0) AS ｶｳﾝﾄ3_基本
      ,IsNull(WK_勤怠締集計_基本.[交通費], 0) AS 交通費_基本
      ,IsNull(WK_勤怠締集計_基本.[応援元交通費], 0) AS 応援元交通費_基本
      ,IsNull(WK_勤怠締集計_基本.[応援先交通費], 0) AS 応援先交通費_基本
      ,IsNull(WK_勤怠締集計_基本.[ｶｳﾝﾄ金額1], 0) AS ｶｳﾝﾄ金額1_基本
      ,IsNull(WK_勤怠締集計_基本.[ｶｳﾝﾄ金額2], 0) AS ｶｳﾝﾄ金額2_基本
      ,IsNull(WK_勤怠締集計_基本.[ｶｳﾝﾄ金額3], 0) AS ｶｳﾝﾄ金額3_基本
      ,(IsNull(WK_勤怠締集計_基本.[ｶｳﾝﾄ金額1], 0) + IsNull(WK_勤怠締集計_基本.[ｶｳﾝﾄ金額2], 0) + IsNull(WK_勤怠締集計_基本.[ｶｳﾝﾄ金額3], 0)) AS ｶｳﾝﾄ金額合計_基本
--土曜
      ,'土曜' AS [適用区分_土曜]
      ,IsNull(WK_勤怠締集計_土曜.[区分0件数], 0) AS 通常回数_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分0時間], 0) AS 通常時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分1件数], 0) AS 休出回数_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分1時間], 0) AS 休出時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分2件数], 0) AS 公休回数_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分2時間], 0) AS 公休時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分3件数], 0) AS 有休回数_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分3時間], 0) AS 有休時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分4件数], 0) AS 代休回数_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分4時間], 0) AS 代休時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分5件数], 0) AS 欠勤回数_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分5時間], 0) AS 欠勤時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分6件数], 0) AS 忌引回数_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分6時間], 0) AS 忌引時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分7件数], 0) AS 勤務区分7回数_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分7時間], 0) AS 勤務区分7時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分8件数], 0) AS 勤務区分8回数_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分8時間], 0) AS 勤務区分8時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分9件数], 0) AS 勤務区分9回数_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分9時間], 0) AS 勤務区分9時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分0件数] + WK_勤怠締集計_土曜.[区分1件数]
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN WK_勤怠締集計_土曜.[区分7件数] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN WK_勤怠締集計_土曜.[区分8件数] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN WK_勤怠締集計_土曜.[区分9件数] ELSE 0 END, 0) AS 出勤回数_土曜
      ,IsNull(WK_勤怠締集計_土曜.[区分0時間] + WK_勤怠締集計_土曜.[区分1時間]
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN WK_勤怠締集計_土曜.[区分7時間] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN WK_勤怠締集計_土曜.[区分8時間] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN WK_勤怠締集計_土曜.[区分9時間] ELSE 0 END, 0) AS 出勤時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[実労働時間], 0) AS 実労働時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[実労働時間] - WK_勤怠締集計_土曜.[残業時間], 0) AS 通常労働時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価1時間], 0) AS 単価1時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価2時間], 0) AS 単価2時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価3時間], 0) AS 単価3時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価4時間], 0) AS 単価4時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価1金額], 0) AS 単価1金額_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価2金額], 0) AS 単価2金額_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価3金額], 0) AS 単価3金額_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価4金額], 0) AS 単価4金額_土曜
      ,IsNull(WK_勤怠締集計_土曜.[残業金額], 0) AS 残業金額_土曜
      ,IsNull(WK_勤怠締集計_土曜.[休憩1時間], 0) AS 休憩1時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[休憩2時間], 0) AS 休憩2時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[休憩3時間], 0) AS 休憩3時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[残業時間], 0) AS 残業時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[普通残業時間], 0) AS 普通残業時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価1残業時間], 0) AS 単価1残業時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価2残業時間], 0) AS 単価2残業時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価3残業時間], 0) AS 単価3残業時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価4残業時間], 0) AS 単価4残業時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[深夜時間], 0) AS 深夜時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[深夜残業時間], 0) AS 深夜残業時間_土曜
      ,ISNULL(WK_勤怠締集計_土曜.[休出深夜時間], 0) AS 休出深夜時間_土曜
      ,ISNULL(WK_勤怠締集計_土曜.[休出深夜残業時間], 0) AS 休出深夜残業時間_土曜
      ,ISNULL(WK_勤怠締集計_土曜.[休出残業時間], 0) AS 休出残業時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[早出時間], 0) AS 早出時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[遅刻時間], 0) AS 遅刻時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[早退時間], 0) AS 早退時間_土曜
      ,IsNull(WK_勤怠締集計_土曜.[人件費], 0) AS 人件費_土曜
      ,IsNull(WK_勤怠締集計_土曜.[人件費累計], 0) AS 人件費累計_土曜
      ,IsNull(WK_勤怠締集計_土曜.[基本単価], 0) AS 基本単価_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価1], 0) AS 単価1_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価2], 0) AS 単価2_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価3], 0) AS 単価3_土曜
      ,IsNull(WK_勤怠締集計_土曜.[単価4], 0) AS 単価4_土曜
      ,IsNull(WK_勤怠締集計_土曜.[新単価開始日], 0) AS 新単価開始日_土曜
      ,IsNull(WK_勤怠締集計_土曜.[新基本単価], 0) AS 新基本単価_土曜
      ,IsNull(WK_勤怠締集計_土曜.[新単価1], 0) AS 新単価1_土曜
      ,IsNull(WK_勤怠締集計_土曜.[新単価2], 0) AS 新単価2_土曜
      ,IsNull(WK_勤怠締集計_土曜.[新単価3], 0) AS 新単価3_土曜
      ,IsNull(WK_勤怠締集計_土曜.[新単価4], 0) AS 新単価4_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ﾏｽﾀ日給], 0) AS ﾏｽﾀ日給_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ﾏｽﾀ基本単価], 0) AS ﾏｽﾀ基本単価_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ﾏｽﾀ単価UP適用区分], 0) AS ﾏｽﾀ単価UP適用区分_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ﾏｽﾀ単価1], 0) AS ﾏｽﾀ単価1_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ﾏｽﾀ単価2], 0) AS ﾏｽﾀ単価2_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ﾏｽﾀ単価3], 0) AS ﾏｽﾀ単価3_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ﾏｽﾀ単価4], 0) AS ﾏｽﾀ単価4_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ﾏｽﾀ新日給], 0) AS ﾏｽﾀ新日給_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ﾏｽﾀ新基本単価], 0) AS ﾏｽﾀ新基本単価_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ﾏｽﾀ新単価UP適用区分], 0) AS ﾏｽﾀ新単価UP適用区分_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ﾏｽﾀ新単価1], 0) AS ﾏｽﾀ新単価1_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ﾏｽﾀ新単価2], 0) AS ﾏｽﾀ新単価2_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ﾏｽﾀ新単価3], 0) AS ﾏｽﾀ新単価3_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ﾏｽﾀ新単価4], 0) AS ﾏｽﾀ新単価4_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ｶｳﾝﾄ1], 0) AS ｶｳﾝﾄ1_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ｶｳﾝﾄ2], 0) AS ｶｳﾝﾄ2_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ｶｳﾝﾄ3], 0) AS ｶｳﾝﾄ3_土曜
      ,IsNull(WK_勤怠締集計_土曜.[交通費], 0) AS 交通費_土曜
      ,IsNull(WK_勤怠締集計_土曜.[応援元交通費], 0) AS 応援元交通費_土曜
      ,IsNull(WK_勤怠締集計_土曜.[応援先交通費], 0) AS 応援先交通費_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ｶｳﾝﾄ金額1], 0) AS ｶｳﾝﾄ金額1_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ｶｳﾝﾄ金額2], 0) AS ｶｳﾝﾄ金額2_土曜
      ,IsNull(WK_勤怠締集計_土曜.[ｶｳﾝﾄ金額3], 0) AS ｶｳﾝﾄ金額3_土曜
      ,(IsNull(WK_勤怠締集計_土曜.[ｶｳﾝﾄ金額1], 0) + IsNull(WK_勤怠締集計_土曜.[ｶｳﾝﾄ金額2], 0) + IsNull(WK_勤怠締集計_土曜.[ｶｳﾝﾄ金額3], 0)) AS ｶｳﾝﾄ金額合計_土曜
--日祝
      ,'日祝' AS [適用区分_日祝]
      ,IsNull(WK_勤怠締集計_日祝.[区分0件数], 0) AS 通常回数_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分0時間], 0) AS 通常時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分1件数], 0) AS 休出回数_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分1時間], 0) AS 休出時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分2件数], 0) AS 公休回数_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分2時間], 0) AS 公休時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分3件数], 0) AS 有休回数_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分3時間], 0) AS 有休時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分4件数], 0) AS 代休回数_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分4時間], 0) AS 代休時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分5件数], 0) AS 欠勤回数_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分5時間], 0) AS 欠勤時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分6件数], 0) AS 忌引回数_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分6時間], 0) AS 忌引時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分7件数], 0) AS 勤務区分7回数_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分7時間], 0) AS 勤務区分7時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分8件数], 0) AS 勤務区分8回数_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分8時間], 0) AS 勤務区分8時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分9件数], 0) AS 勤務区分9回数_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分9時間], 0) AS 勤務区分9時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分0件数] + WK_勤怠締集計_日祝.[区分1件数]
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN WK_勤怠締集計_日祝.[区分7件数] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN WK_勤怠締集計_日祝.[区分8件数] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN WK_勤怠締集計_日祝.[区分9件数] ELSE 0 END, 0) AS 出勤回数_日祝
      ,IsNull(WK_勤怠締集計_日祝.[区分0時間] + WK_勤怠締集計_日祝.[区分1時間]
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN WK_勤怠締集計_日祝.[区分7時間] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN WK_勤怠締集計_日祝.[区分8時間] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN WK_勤怠締集計_日祝.[区分9時間] ELSE 0 END, 0) AS 出勤時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[実労働時間], 0) AS 実労働時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[実労働時間] - WK_勤怠締集計_日祝.[残業時間], 0) AS 通常労働時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価1時間], 0) AS 単価1時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価2時間], 0) AS 単価2時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価3時間], 0) AS 単価3時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価4時間], 0) AS 単価4時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価1金額], 0) AS 単価1金額_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価2金額], 0) AS 単価2金額_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価3金額], 0) AS 単価3金額_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価4金額], 0) AS 単価4金額_日祝
      ,IsNull(WK_勤怠締集計_日祝.[残業金額], 0) AS 残業金額_日祝
      ,IsNull(WK_勤怠締集計_日祝.[休憩1時間], 0) AS 休憩1時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[休憩2時間], 0) AS 休憩2時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[休憩3時間], 0) AS 休憩3時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[残業時間], 0) AS 残業時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[普通残業時間], 0) AS 普通残業時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価1残業時間], 0) AS 単価1残業時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価2残業時間], 0) AS 単価2残業時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価3残業時間], 0) AS 単価3残業時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価4残業時間], 0) AS 単価4残業時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[深夜時間], 0) AS 深夜時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[深夜残業時間], 0) AS 深夜残業時間_日祝
      ,ISNULL(WK_勤怠締集計_日祝.[休出深夜時間], 0) AS 休出深夜時間_日祝
      ,ISNULL(WK_勤怠締集計_日祝.[休出深夜残業時間], 0) AS 休出深夜残業時間_日祝
      ,ISNULL(WK_勤怠締集計_日祝.[休出残業時間], 0) AS 休出残業時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[早出時間], 0) AS 早出時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[遅刻時間], 0) AS 遅刻時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[早退時間], 0) AS 早退時間_日祝
      ,IsNull(WK_勤怠締集計_日祝.[人件費], 0) AS 人件費_日祝
      ,IsNull(WK_勤怠締集計_日祝.[人件費累計], 0) AS 人件費累計_日祝
      ,IsNull(WK_勤怠締集計_日祝.[基本単価], 0) AS 基本単価_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価1], 0) AS 単価1_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価2], 0) AS 単価2_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価3], 0) AS 単価3_日祝
      ,IsNull(WK_勤怠締集計_日祝.[単価4], 0) AS 単価4_日祝
      ,IsNull(WK_勤怠締集計_日祝.[新単価開始日], 0) AS 新単価開始日_日祝
      ,IsNull(WK_勤怠締集計_日祝.[新基本単価], 0) AS 新基本単価_日祝
      ,IsNull(WK_勤怠締集計_日祝.[新単価1], 0) AS 新単価1_日祝
      ,IsNull(WK_勤怠締集計_日祝.[新単価2], 0) AS 新単価2_日祝
      ,IsNull(WK_勤怠締集計_日祝.[新単価3], 0) AS 新単価3_日祝
      ,IsNull(WK_勤怠締集計_日祝.[新単価4], 0) AS 新単価4_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ﾏｽﾀ日給], 0) AS ﾏｽﾀ日給_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ﾏｽﾀ基本単価], 0) AS ﾏｽﾀ基本単価_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ﾏｽﾀ単価UP適用区分], 0) AS ﾏｽﾀ単価UP適用区分_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ﾏｽﾀ単価1], 0) AS ﾏｽﾀ単価1_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ﾏｽﾀ単価2], 0) AS ﾏｽﾀ単価2_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ﾏｽﾀ単価3], 0) AS ﾏｽﾀ単価3_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ﾏｽﾀ単価4], 0) AS ﾏｽﾀ単価4_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ﾏｽﾀ新日給], 0) AS ﾏｽﾀ新日給_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ﾏｽﾀ新基本単価], 0) AS ﾏｽﾀ新基本単価_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ﾏｽﾀ新単価UP適用区分], 0) AS ﾏｽﾀ新単価UP適用区分_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ﾏｽﾀ新単価1], 0) AS ﾏｽﾀ新単価1_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ﾏｽﾀ新単価2], 0) AS ﾏｽﾀ新単価2_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ﾏｽﾀ新単価3], 0) AS ﾏｽﾀ新単価3_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ﾏｽﾀ新単価4], 0) AS ﾏｽﾀ新単価4_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ｶｳﾝﾄ1], 0) AS ｶｳﾝﾄ1_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ｶｳﾝﾄ2], 0) AS ｶｳﾝﾄ2_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ｶｳﾝﾄ3], 0) AS ｶｳﾝﾄ3_日祝
      ,IsNull(WK_勤怠締集計_日祝.[交通費], 0) AS 交通費_日祝
      ,IsNull(WK_勤怠締集計_日祝.[応援元交通費], 0) AS 応援元交通費_日祝
      ,IsNull(WK_勤怠締集計_日祝.[応援先交通費], 0) AS 応援先交通費_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ｶｳﾝﾄ金額1], 0) AS ｶｳﾝﾄ金額1_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ｶｳﾝﾄ金額2], 0) AS ｶｳﾝﾄ金額2_日祝
      ,IsNull(WK_勤怠締集計_日祝.[ｶｳﾝﾄ金額3], 0) AS ｶｳﾝﾄ金額3_日祝
      ,(IsNull(WK_勤怠締集計_日祝.[ｶｳﾝﾄ金額1], 0) + IsNull(WK_勤怠締集計_日祝.[ｶｳﾝﾄ金額2], 0) + IsNull(WK_勤怠締集計_日祝.[ｶｳﾝﾄ金額3], 0)) AS ｶｳﾝﾄ金額合計_日祝
--SP1
      ,'SP1' AS [適用区分_SP1]
      ,IsNull(WK_勤怠締集計_SP1.[区分0件数], 0) AS 通常回数_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分0時間], 0) AS 通常時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分1件数], 0) AS 休出回数_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分1時間], 0) AS 休出時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分2件数], 0) AS 公休回数_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分2時間], 0) AS 公休時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分3件数], 0) AS 有休回数_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分3時間], 0) AS 有休時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分4件数], 0) AS 代休回数_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分4時間], 0) AS 代休時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分5件数], 0) AS 欠勤回数_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分5時間], 0) AS 欠勤時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分6件数], 0) AS 忌引回数_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分6時間], 0) AS 忌引時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分7件数], 0) AS 勤務区分7回数_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分7時間], 0) AS 勤務区分7時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分8件数], 0) AS 勤務区分8回数_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分8時間], 0) AS 勤務区分8時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分9件数], 0) AS 勤務区分9回数_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分9時間], 0) AS 勤務区分9時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分0件数] + WK_勤怠締集計_SP1.[区分1件数]
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN WK_勤怠締集計_SP1.[区分7件数] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN WK_勤怠締集計_SP1.[区分8件数] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN WK_勤怠締集計_SP1.[区分9件数] ELSE 0 END, 0) AS 出勤回数_SP1
      ,IsNull(WK_勤怠締集計_SP1.[区分0時間] + WK_勤怠締集計_SP1.[区分1時間]
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN WK_勤怠締集計_SP1.[区分7時間] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN WK_勤怠締集計_SP1.[区分8時間] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN WK_勤怠締集計_SP1.[区分9時間] ELSE 0 END, 0) AS 出勤時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[実労働時間], 0) AS 実労働時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[実労働時間] - WK_勤怠締集計_SP1.[残業時間], 0) AS 通常労働時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価1時間], 0) AS 単価1時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価2時間], 0) AS 単価2時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価3時間], 0) AS 単価3時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価4時間], 0) AS 単価4時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価1金額], 0) AS 単価1金額_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価2金額], 0) AS 単価2金額_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価3金額], 0) AS 単価3金額_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価4金額], 0) AS 単価4金額_SP1
      ,IsNull(WK_勤怠締集計_SP1.[残業金額], 0) AS 残業金額_SP1
      ,IsNull(WK_勤怠締集計_SP1.[休憩1時間], 0) AS 休憩1時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[休憩2時間], 0) AS 休憩2時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[休憩3時間], 0) AS 休憩3時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[残業時間], 0) AS 残業時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[普通残業時間], 0) AS 普通残業時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価1残業時間], 0) AS 単価1残業時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価2残業時間], 0) AS 単価2残業時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価3残業時間], 0) AS 単価3残業時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価4残業時間], 0) AS 単価4残業時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[深夜時間], 0) AS 深夜時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[深夜残業時間], 0) AS 深夜残業時間_SP1
      ,ISNULL(WK_勤怠締集計_SP1.[休出深夜時間], 0) AS 休出深夜時間_SP1
      ,ISNULL(WK_勤怠締集計_SP1.[休出深夜残業時間], 0) AS 休出深夜残業時間_SP1
      ,ISNULL(WK_勤怠締集計_SP1.[休出残業時間], 0) AS 休出残業時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[早出時間], 0) AS 早出時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[遅刻時間], 0) AS 遅刻時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[早退時間], 0) AS 早退時間_SP1
      ,IsNull(WK_勤怠締集計_SP1.[人件費], 0) AS 人件費_SP1
      ,IsNull(WK_勤怠締集計_SP1.[人件費累計], 0) AS 人件費累計_SP1
      ,IsNull(WK_勤怠締集計_SP1.[基本単価], 0) AS 基本単価_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価1], 0) AS 単価1_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価2], 0) AS 単価2_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価3], 0) AS 単価3_SP1
      ,IsNull(WK_勤怠締集計_SP1.[単価4], 0) AS 単価4_SP1
      ,IsNull(WK_勤怠締集計_SP1.[新単価開始日], 0) AS 新単価開始日_SP1
      ,IsNull(WK_勤怠締集計_SP1.[新基本単価], 0) AS 新基本単価_SP1
      ,IsNull(WK_勤怠締集計_SP1.[新単価1], 0) AS 新単価1_SP1
      ,IsNull(WK_勤怠締集計_SP1.[新単価2], 0) AS 新単価2_SP1
      ,IsNull(WK_勤怠締集計_SP1.[新単価3], 0) AS 新単価3_SP1
      ,IsNull(WK_勤怠締集計_SP1.[新単価4], 0) AS 新単価4_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ﾏｽﾀ日給], 0) AS ﾏｽﾀ日給_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ﾏｽﾀ基本単価], 0) AS ﾏｽﾀ基本単価_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ﾏｽﾀ単価UP適用区分], 0) AS ﾏｽﾀ単価UP適用区分_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ﾏｽﾀ単価1], 0) AS ﾏｽﾀ単価1_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ﾏｽﾀ単価2], 0) AS ﾏｽﾀ単価2_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ﾏｽﾀ単価3], 0) AS ﾏｽﾀ単価3_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ﾏｽﾀ単価4], 0) AS ﾏｽﾀ単価4_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ﾏｽﾀ新日給], 0) AS ﾏｽﾀ新日給_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ﾏｽﾀ新基本単価], 0) AS ﾏｽﾀ新基本単価_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ﾏｽﾀ新単価UP適用区分], 0) AS ﾏｽﾀ新単価UP適用区分_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ﾏｽﾀ新単価1], 0) AS ﾏｽﾀ新単価1_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ﾏｽﾀ新単価2], 0) AS ﾏｽﾀ新単価2_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ﾏｽﾀ新単価3], 0) AS ﾏｽﾀ新単価3_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ﾏｽﾀ新単価4], 0) AS ﾏｽﾀ新単価4_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ｶｳﾝﾄ1], 0) AS ｶｳﾝﾄ1_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ｶｳﾝﾄ2], 0) AS ｶｳﾝﾄ2_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ｶｳﾝﾄ3], 0) AS ｶｳﾝﾄ3_SP1
      ,IsNull(WK_勤怠締集計_SP1.[交通費], 0) AS 交通費_SP1
      ,IsNull(WK_勤怠締集計_SP1.[応援元交通費], 0) AS 応援元交通費_SP1
      ,IsNull(WK_勤怠締集計_SP1.[応援先交通費], 0) AS 応援先交通費_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ｶｳﾝﾄ金額1], 0) AS ｶｳﾝﾄ金額1_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ｶｳﾝﾄ金額2], 0) AS ｶｳﾝﾄ金額2_SP1
      ,IsNull(WK_勤怠締集計_SP1.[ｶｳﾝﾄ金額3], 0) AS ｶｳﾝﾄ金額3_SP1
      ,(IsNull(WK_勤怠締集計_SP1.[ｶｳﾝﾄ金額1], 0) + IsNull(WK_勤怠締集計_SP1.[ｶｳﾝﾄ金額2], 0) + IsNull(WK_勤怠締集計_SP1.[ｶｳﾝﾄ金額3], 0)) AS ｶｳﾝﾄ金額合計_SP1
--SP2
      ,'SP2' AS [適用区分_SP2]
      ,IsNull(WK_勤怠締集計_SP2.[区分0件数], 0) AS 通常回数_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分0時間], 0) AS 通常時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分1件数], 0) AS 休出回数_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分1時間], 0) AS 休出時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分2件数], 0) AS 公休回数_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分2時間], 0) AS 公休時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分3件数], 0) AS 有休回数_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分3時間], 0) AS 有休時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分4件数], 0) AS 代休回数_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分4時間], 0) AS 代休時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分5件数], 0) AS 欠勤回数_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分5時間], 0) AS 欠勤時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分6件数], 0) AS 忌引回数_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分6時間], 0) AS 忌引時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分7件数], 0) AS 勤務区分7回数_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分7時間], 0) AS 勤務区分7時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分8件数], 0) AS 勤務区分8回数_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分8時間], 0) AS 勤務区分8時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分9件数], 0) AS 勤務区分9回数_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分9時間], 0) AS 勤務区分9時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分0件数] + WK_勤怠締集計_SP2.[区分1件数]
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN WK_勤怠締集計_SP2.[区分7件数] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN WK_勤怠締集計_SP2.[区分8件数] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN WK_勤怠締集計_SP2.[区分9件数] ELSE 0 END, 0) AS 出勤回数_SP2
      ,IsNull(WK_勤怠締集計_SP2.[区分0時間] + WK_勤怠締集計_SP2.[区分1時間]
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN WK_勤怠締集計_SP2.[区分7時間] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN WK_勤怠締集計_SP2.[区分8時間] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN WK_勤怠締集計_SP2.[区分9時間] ELSE 0 END, 0) AS 出勤時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[実労働時間], 0) AS 実労働時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[実労働時間] - WK_勤怠締集計_SP2.[残業時間], 0) AS 通常労働時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価1時間], 0) AS 単価1時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価2時間], 0) AS 単価2時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価3時間], 0) AS 単価3時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価4時間], 0) AS 単価4時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価1金額], 0) AS 単価1金額_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価2金額], 0) AS 単価2金額_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価3金額], 0) AS 単価3金額_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価4金額], 0) AS 単価4金額_SP2
      ,IsNull(WK_勤怠締集計_SP2.[残業金額], 0) AS 残業金額_SP2
      ,IsNull(WK_勤怠締集計_SP2.[休憩1時間], 0) AS 休憩1時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[休憩2時間], 0) AS 休憩2時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[休憩3時間], 0) AS 休憩3時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[残業時間], 0) AS 残業時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[普通残業時間], 0) AS 普通残業時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価1残業時間], 0) AS 単価1残業時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価2残業時間], 0) AS 単価2残業時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価3残業時間], 0) AS 単価3残業時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価4残業時間], 0) AS 単価4残業時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[深夜時間], 0) AS 深夜時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[深夜残業時間], 0) AS 深夜残業時間_SP2
      ,ISNULL(WK_勤怠締集計_SP2.[休出深夜時間], 0) AS 休出深夜時間_SP2
      ,ISNULL(WK_勤怠締集計_SP2.[休出深夜残業時間], 0) AS 休出深夜残業時間_SP2
      ,ISNULL(WK_勤怠締集計_SP2.[休出残業時間], 0) AS 休出残業時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[早出時間], 0) AS 早出時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[遅刻時間], 0) AS 遅刻時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[早退時間], 0) AS 早退時間_SP2
      ,IsNull(WK_勤怠締集計_SP2.[人件費], 0) AS 人件費_SP2
      ,IsNull(WK_勤怠締集計_SP2.[人件費累計], 0) AS 人件費累計_SP2
      ,IsNull(WK_勤怠締集計_SP2.[基本単価], 0) AS 基本単価_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価1], 0) AS 単価1_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価2], 0) AS 単価2_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価3], 0) AS 単価3_SP2
      ,IsNull(WK_勤怠締集計_SP2.[単価4], 0) AS 単価4_SP2
      ,IsNull(WK_勤怠締集計_SP2.[新単価開始日], 0) AS 新単価開始日_SP2
      ,IsNull(WK_勤怠締集計_SP2.[新基本単価], 0) AS 新基本単価_SP2
      ,IsNull(WK_勤怠締集計_SP2.[新単価1], 0) AS 新単価1_SP2
      ,IsNull(WK_勤怠締集計_SP2.[新単価2], 0) AS 新単価2_SP2
      ,IsNull(WK_勤怠締集計_SP2.[新単価3], 0) AS 新単価3_SP2
      ,IsNull(WK_勤怠締集計_SP2.[新単価4], 0) AS 新単価4_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ﾏｽﾀ日給], 0) AS ﾏｽﾀ日給_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ﾏｽﾀ基本単価], 0) AS ﾏｽﾀ基本単価_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ﾏｽﾀ単価UP適用区分], 0) AS ﾏｽﾀ単価UP適用区分_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ﾏｽﾀ単価1], 0) AS ﾏｽﾀ単価1_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ﾏｽﾀ単価2], 0) AS ﾏｽﾀ単価2_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ﾏｽﾀ単価3], 0) AS ﾏｽﾀ単価3_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ﾏｽﾀ単価4], 0) AS ﾏｽﾀ単価4_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ﾏｽﾀ新日給], 0) AS ﾏｽﾀ新日給_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ﾏｽﾀ新基本単価], 0) AS ﾏｽﾀ新基本単価_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ﾏｽﾀ新単価UP適用区分], 0) AS ﾏｽﾀ新単価UP適用区分_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ﾏｽﾀ新単価1], 0) AS ﾏｽﾀ新単価1_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ﾏｽﾀ新単価2], 0) AS ﾏｽﾀ新単価2_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ﾏｽﾀ新単価3], 0) AS ﾏｽﾀ新単価3_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ﾏｽﾀ新単価4], 0) AS ﾏｽﾀ新単価4_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ｶｳﾝﾄ1], 0) AS ｶｳﾝﾄ1_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ｶｳﾝﾄ2], 0) AS ｶｳﾝﾄ2_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ｶｳﾝﾄ3], 0) AS ｶｳﾝﾄ3_SP2
      ,IsNull(WK_勤怠締集計_SP2.[交通費], 0) AS 交通費_SP2
      ,IsNull(WK_勤怠締集計_SP2.[応援元交通費], 0) AS 応援元交通費_SP2
      ,IsNull(WK_勤怠締集計_SP2.[応援先交通費], 0) AS 応援先交通費_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ｶｳﾝﾄ金額1], 0) AS ｶｳﾝﾄ金額1_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ｶｳﾝﾄ金額2], 0) AS ｶｳﾝﾄ金額2_SP2
      ,IsNull(WK_勤怠締集計_SP2.[ｶｳﾝﾄ金額3], 0) AS ｶｳﾝﾄ金額3_SP2
      ,(IsNull(WK_勤怠締集計_SP2.[ｶｳﾝﾄ金額1], 0) + IsNull(WK_勤怠締集計_SP2.[ｶｳﾝﾄ金額2], 0) + IsNull(WK_勤怠締集計_SP2.[ｶｳﾝﾄ金額3], 0)) AS ｶｳﾝﾄ金額合計_SP2
--SP3
      ,'SP3' AS [適用区分_SP3]
      ,IsNull(WK_勤怠締集計_SP3.[区分0件数], 0) AS 通常回数_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分0時間], 0) AS 通常時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分1件数], 0) AS 休出回数_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分1時間], 0) AS 休出時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分2件数], 0) AS 公休回数_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分2時間], 0) AS 公休時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分3件数], 0) AS 有休回数_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分3時間], 0) AS 有休時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分4件数], 0) AS 代休回数_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分4時間], 0) AS 代休時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分5件数], 0) AS 欠勤回数_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分5時間], 0) AS 欠勤時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分6件数], 0) AS 忌引回数_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分6時間], 0) AS 忌引時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分7件数], 0) AS 勤務区分7回数_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分7時間], 0) AS 勤務区分7時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分8件数], 0) AS 勤務区分8回数_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分8時間], 0) AS 勤務区分8時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分9件数], 0) AS 勤務区分9回数_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分9時間], 0) AS 勤務区分9時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分0件数] + WK_勤怠締集計_SP3.[区分1件数]
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN WK_勤怠締集計_SP3.[区分7件数] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN WK_勤怠締集計_SP3.[区分8件数] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN WK_勤怠締集計_SP3.[区分9件数] ELSE 0 END, 0) AS 出勤回数_SP3
      ,IsNull(WK_勤怠締集計_SP3.[区分0時間] + WK_勤怠締集計_SP3.[区分1時間]
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN WK_勤怠締集計_SP3.[区分7時間] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN WK_勤怠締集計_SP3.[区分8時間] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN WK_勤怠締集計_SP3.[区分9時間] ELSE 0 END, 0) AS 出勤時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[実労働時間], 0) AS 実労働時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[実労働時間] - WK_勤怠締集計_SP3.[残業時間], 0) AS 通常労働時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価1時間], 0) AS 単価1時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価2時間], 0) AS 単価2時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価3時間], 0) AS 単価3時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価4時間], 0) AS 単価4時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価1金額], 0) AS 単価1金額_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価2金額], 0) AS 単価2金額_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価3金額], 0) AS 単価3金額_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価4金額], 0) AS 単価4金額_SP3
      ,IsNull(WK_勤怠締集計_SP3.[残業金額], 0) AS 残業金額_SP3
      ,IsNull(WK_勤怠締集計_SP3.[休憩1時間], 0) AS 休憩1時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[休憩2時間], 0) AS 休憩2時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[休憩3時間], 0) AS 休憩3時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[残業時間], 0) AS 残業時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[普通残業時間], 0) AS 普通残業時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価1残業時間], 0) AS 単価1残業時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価2残業時間], 0) AS 単価2残業時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価3残業時間], 0) AS 単価3残業時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価4残業時間], 0) AS 単価4残業時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[深夜時間], 0) AS 深夜時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[深夜残業時間], 0) AS 深夜残業時間_SP3
      ,ISNULL(WK_勤怠締集計_SP3.[休出深夜時間], 0) AS 休出深夜時間_SP3
      ,ISNULL(WK_勤怠締集計_SP3.[休出深夜残業時間], 0) AS 休出深夜残業時間_SP3
      ,ISNULL(WK_勤怠締集計_SP3.[休出残業時間], 0) AS 休出残業時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[早出時間], 0) AS 早出時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[遅刻時間], 0) AS 遅刻時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[早退時間], 0) AS 早退時間_SP3
      ,IsNull(WK_勤怠締集計_SP3.[人件費], 0) AS 人件費_SP3
      ,IsNull(WK_勤怠締集計_SP3.[人件費累計], 0) AS 人件費累計_SP3
      ,IsNull(WK_勤怠締集計_SP3.[基本単価], 0) AS 基本単価_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価1], 0) AS 単価1_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価2], 0) AS 単価2_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価3], 0) AS 単価3_SP3
      ,IsNull(WK_勤怠締集計_SP3.[単価4], 0) AS 単価4_SP3
      ,IsNull(WK_勤怠締集計_SP3.[新単価開始日], 0) AS 新単価開始日_SP3
      ,IsNull(WK_勤怠締集計_SP3.[新基本単価], 0) AS 新基本単価_SP3
      ,IsNull(WK_勤怠締集計_SP3.[新単価1], 0) AS 新単価1_SP3
      ,IsNull(WK_勤怠締集計_SP3.[新単価2], 0) AS 新単価2_SP3
      ,IsNull(WK_勤怠締集計_SP3.[新単価3], 0) AS 新単価3_SP3
      ,IsNull(WK_勤怠締集計_SP3.[新単価4], 0) AS 新単価4_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ﾏｽﾀ日給], 0) AS ﾏｽﾀ日給_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ﾏｽﾀ基本単価], 0) AS ﾏｽﾀ基本単価_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ﾏｽﾀ単価UP適用区分], 0) AS ﾏｽﾀ単価UP適用区分_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ﾏｽﾀ単価1], 0) AS ﾏｽﾀ単価1_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ﾏｽﾀ単価2], 0) AS ﾏｽﾀ単価2_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ﾏｽﾀ単価3], 0) AS ﾏｽﾀ単価3_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ﾏｽﾀ単価4], 0) AS ﾏｽﾀ単価4_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ﾏｽﾀ新日給], 0) AS ﾏｽﾀ新日給_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ﾏｽﾀ新基本単価], 0) AS ﾏｽﾀ新基本単価_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ﾏｽﾀ新単価UP適用区分], 0) AS ﾏｽﾀ新単価UP適用区分_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ﾏｽﾀ新単価1], 0) AS ﾏｽﾀ新単価1_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ﾏｽﾀ新単価2], 0) AS ﾏｽﾀ新単価2_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ﾏｽﾀ新単価3], 0) AS ﾏｽﾀ新単価3_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ﾏｽﾀ新単価4], 0) AS ﾏｽﾀ新単価4_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ｶｳﾝﾄ1], 0) AS ｶｳﾝﾄ1_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ｶｳﾝﾄ2], 0) AS ｶｳﾝﾄ2_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ｶｳﾝﾄ3], 0) AS ｶｳﾝﾄ3_SP3
      ,IsNull(WK_勤怠締集計_SP3.[交通費], 0) AS 交通費_SP3
      ,IsNull(WK_勤怠締集計_SP3.[応援元交通費], 0) AS 応援元交通費_SP3
      ,IsNull(WK_勤怠締集計_SP3.[応援先交通費], 0) AS 応援先交通費_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ｶｳﾝﾄ金額1], 0) AS ｶｳﾝﾄ金額1_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ｶｳﾝﾄ金額2], 0) AS ｶｳﾝﾄ金額2_SP3
      ,IsNull(WK_勤怠締集計_SP3.[ｶｳﾝﾄ金額3], 0) AS ｶｳﾝﾄ金額3_SP3
      ,(IsNull(WK_勤怠締集計_SP3.[ｶｳﾝﾄ金額1], 0) + IsNull(WK_勤怠締集計_SP3.[ｶｳﾝﾄ金額2], 0) + IsNull(WK_勤怠締集計_SP3.[ｶｳﾝﾄ金額3], 0)) AS ｶｳﾝﾄ金額合計_SP3
      ,WK_勤怠締集計_MST.[更新日付]
      ,WK_勤怠締集計_MST.[年月] + '/01' AS 年月日
      ,ISNULL([M_社員].[店舗CD], 0) AS [店舗CD]
      ,ISNULL([M_店舗].[店舗名称], '') AS [店舗名称]
      ,ISNULL([M_社員].[部署CD], 0) AS [部署CD]
      ,ISNULL([M_部署].[部署名称], '') AS [部署名称]
      ,ISNULL([M_社員].[店舗CD], 0) AS 所属店舗CD
      ,ISNULL([M_店舗].[店舗名称], '') AS 所属店舗名称
      ,ISNULL([M_店舗].[地区CD], 0) AS 地区CD
      ,ISNULL([M_地区].[地区名称], '') AS 地区名称
      ,ISNULL([M_店舗].[業態CD], 0) AS 業態CD
      ,ISNULL([M_業態].[業態名称], '') AS 業態名称
      ,ISNULL([M_社員].[部署CD], 0) AS 所属部署CD
      ,ISNULL([M_部署].[部署名称], '') AS 所属部署名称
      ,[M_社員].[給与区分]
      ,CASE [M_社員].[給与区分] WHEN 0 THEN '月給' WHEN 1 THEN '日給' WHEN 2 THEN '時給' ELSE '' END AS 給与区分名
      ,ISNULL([M_社員].[管理区分], 0) AS 管理区分
      ,ISNULL(管理区分1.[管理区分名称], '') AS 管理区分1名称
      ,ISNULL([M_社員].[管理区分2], 0) AS 管理区分2
      ,ISNULL(管理区分2.[管理区分名称], '') AS 管理区分2名称
      ,ISNULL([M_社員].[管理区分3], 0) AS 管理区分3
      ,ISNULL(管理区分3.[管理区分名称], '') AS 管理区分3名称
  FROM (SELECT DISTINCT SESSIONID,[作成日時],[サーバー名],[企業CD],[年月],[社員CD],[社員区分],[氏名],[更新日付] 
  		FROM [W_DL_B_勤怠締集計F]
		) AS WK_勤怠締集計_MST
  LEFT JOIN [W_DL_B_勤怠締集計F] AS WK_勤怠締集計_基本
    ON [WK_勤怠締集計_基本].SESSIONID    = WK_勤怠締集計_MST.SESSIONID
   AND [WK_勤怠締集計_基本].[作成日時]   = WK_勤怠締集計_MST.[作成日時]
   AND [WK_勤怠締集計_基本].[サーバー名] = WK_勤怠締集計_MST.[サーバー名]
   AND [WK_勤怠締集計_基本].[企業CD]     = WK_勤怠締集計_MST.[企業CD]
   AND [WK_勤怠締集計_基本].[社員CD]     = WK_勤怠締集計_MST.[社員CD]
   AND [WK_勤怠締集計_基本].[年月]       = WK_勤怠締集計_MST.[年月]
   AND [WK_勤怠締集計_基本].[適用区分]   = 0
  LEFT JOIN [W_DL_B_勤怠締集計F] AS WK_勤怠締集計_土曜
    ON [WK_勤怠締集計_土曜].SESSIONID    = WK_勤怠締集計_MST.SESSIONID
   AND [WK_勤怠締集計_土曜].[作成日時]   = WK_勤怠締集計_MST.[作成日時]
   AND [WK_勤怠締集計_土曜].[サーバー名] = WK_勤怠締集計_MST.[サーバー名]
   AND [WK_勤怠締集計_土曜].[企業CD]     = WK_勤怠締集計_MST.[企業CD]
   AND [WK_勤怠締集計_土曜].[社員CD]     = WK_勤怠締集計_MST.[社員CD]
   AND [WK_勤怠締集計_土曜].[年月]       = WK_勤怠締集計_MST.[年月]
   AND [WK_勤怠締集計_土曜].[適用区分]   = 1
  LEFT JOIN [W_DL_B_勤怠締集計F] AS WK_勤怠締集計_日祝
    ON [WK_勤怠締集計_日祝].SESSIONID    = WK_勤怠締集計_MST.SESSIONID
   AND [WK_勤怠締集計_日祝].[作成日時]   = WK_勤怠締集計_MST.[作成日時]
   AND [WK_勤怠締集計_日祝].[サーバー名] = WK_勤怠締集計_MST.[サーバー名]
   AND [WK_勤怠締集計_日祝].[企業CD]     = WK_勤怠締集計_MST.[企業CD]
   AND [WK_勤怠締集計_日祝].[社員CD]     = WK_勤怠締集計_MST.[社員CD]
   AND [WK_勤怠締集計_日祝].[年月]       = WK_勤怠締集計_MST.[年月]
   AND [WK_勤怠締集計_日祝].[適用区分]   = 2
  LEFT JOIN [W_DL_B_勤怠締集計F] AS WK_勤怠締集計_SP1
    ON [WK_勤怠締集計_SP1].SESSIONID    = WK_勤怠締集計_MST.SESSIONID
   AND [WK_勤怠締集計_SP1].[作成日時]   = WK_勤怠締集計_MST.[作成日時]
   AND [WK_勤怠締集計_SP1].[サーバー名] = WK_勤怠締集計_MST.[サーバー名]
   AND [WK_勤怠締集計_SP1].[企業CD]     = WK_勤怠締集計_MST.[企業CD]
   AND [WK_勤怠締集計_SP1].[社員CD]     = WK_勤怠締集計_MST.[社員CD]
   AND [WK_勤怠締集計_SP1].[年月]       = WK_勤怠締集計_MST.[年月]
   AND [WK_勤怠締集計_SP1].[適用区分]   = 3
  LEFT JOIN [W_DL_B_勤怠締集計F] AS WK_勤怠締集計_SP2
    ON [WK_勤怠締集計_SP2].SESSIONID    = WK_勤怠締集計_MST.SESSIONID
   AND [WK_勤怠締集計_SP2].[作成日時]   = WK_勤怠締集計_MST.[作成日時]
   AND [WK_勤怠締集計_SP2].[サーバー名] = WK_勤怠締集計_MST.[サーバー名]
   AND [WK_勤怠締集計_SP2].[企業CD]     = WK_勤怠締集計_MST.[企業CD]
   AND [WK_勤怠締集計_SP2].[社員CD]     = WK_勤怠締集計_MST.[社員CD]
   AND [WK_勤怠締集計_SP2].[年月]       = WK_勤怠締集計_MST.[年月]
   AND [WK_勤怠締集計_SP2].[適用区分]   = 4
  LEFT JOIN [W_DL_B_勤怠締集計F] AS WK_勤怠締集計_SP3
    ON [WK_勤怠締集計_SP3].SESSIONID    = WK_勤怠締集計_MST.SESSIONID
   AND [WK_勤怠締集計_SP3].[作成日時]   = WK_勤怠締集計_MST.[作成日時]
   AND [WK_勤怠締集計_SP3].[サーバー名] = WK_勤怠締集計_MST.[サーバー名]
   AND [WK_勤怠締集計_SP3].[企業CD]     = WK_勤怠締集計_MST.[企業CD]
   AND [WK_勤怠締集計_SP3].[社員CD]     = WK_勤怠締集計_MST.[社員CD]
   AND [WK_勤怠締集計_SP3].[年月]       = WK_勤怠締集計_MST.[年月]
   AND [WK_勤怠締集計_SP3].[適用区分]   = 5
  LEFT JOIN [M_企業]
    ON [M_企業].[企業CD] = WK_勤怠締集計_MST.[企業CD]
  LEFT JOIN [M_社員]
    ON [M_社員].[企業CD] = WK_勤怠締集計_MST.[企業CD]
   AND [M_社員].[社員CD] = WK_勤怠締集計_MST.[社員CD]
  LEFT JOIN [M_店舗] -- 締時にM_社員の新旧移行は行われるので、M_社員.(旧)店舗CDを使用すればよい
    ON [M_店舗].[企業CD] = [M_社員].[企業CD]
   AND [M_店舗].[店舗CD] = [M_社員].[店舗CD]
  LEFT JOIN [M_部署] -- 締時にM_社員の新旧移行は行われるので、M_社員.(旧)部署CDを使用すればよい
    ON [M_部署].[企業CD] = [M_社員].[企業CD]
   AND [M_部署].[部署CD] = [M_社員].[部署CD]
  LEFT JOIN [M_地区]
    ON [M_地区].[企業CD] = [M_店舗].[企業CD]
   AND [M_地区].[地区CD] = [M_店舗].[地区CD]
  LEFT JOIN [M_業態]
    ON [M_業態].[企業CD] = [M_店舗].[企業CD]
   AND [M_業態].[業態CD] = [M_店舗].[業態CD]
  LEFT JOIN [M_管理区分] AS 管理区分1
    ON 管理区分1.[企業CD]     = M_社員.[企業CD]
   AND 管理区分1.[管理区分CD] = M_社員.[管理区分]
  LEFT JOIN [M_管理区分] AS 管理区分2
    ON 管理区分2.[企業CD]     = M_社員.[企業CD]
   AND 管理区分2.[管理区分CD] = M_社員.[管理区分2]
  LEFT JOIN [M_管理区分] AS 管理区分3
    ON 管理区分3.[企業CD]     = M_社員.[企業CD]
   AND 管理区分3.[管理区分CD] = M_社員.[管理区分3]
  LEFT JOIN [M_企業修正] AS FC判定用企業修正
    ON FC判定用企業修正.[企業CD]   = [M_店舗].[FCｵｰﾅｰ企業CD]
   AND FC判定用企業修正.FC店舗設定 = 1
  LEFT JOIN [M_勤怠基本勤務区分設定] AS M_勤怠基本勤務区分設定7
    ON M_勤怠基本勤務区分設定7.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], WK_勤怠締集計_MST.[企業CD])
   AND M_勤怠基本勤務区分設定7.[区分] = 7
  LEFT JOIN [M_勤怠基本勤務区分設定] AS M_勤怠基本勤務区分設定8
    ON M_勤怠基本勤務区分設定8.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], WK_勤怠締集計_MST.[企業CD])
   AND M_勤怠基本勤務区分設定8.[区分] = 8
  LEFT JOIN [M_勤怠基本勤務区分設定] AS M_勤怠基本勤務区分設定9
    ON M_勤怠基本勤務区分設定9.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], WK_勤怠締集計_MST.[企業CD])
   AND M_勤怠基本勤務区分設定9.区分 = 9


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
