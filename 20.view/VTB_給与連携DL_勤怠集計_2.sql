if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VTB_給与連携DL_勤怠集計_2]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VTB_給与連携DL_勤怠集計_2]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--*************************************************************
--****** オブジェクト : [VTB_給与連携DL_勤怠集計_2]
--****** 更新履歴     : Rev 13.4.10  VTB_給与連携DL_勤怠集計(Rev 12.12.20)から複写して、[休日深夜残業時間]の追加 by 吉村
--****** 更新履歴     : Rev 14.5.7 [休出残業時間]の対応 by 高木
--****** 更新履歴     : Rev 14.8.6  [ｶｳﾝﾄ金額合計]の追加 by 内田
--*************************************************************

CREATE VIEW VTB_給与連携DL_勤怠集計_2

AS

SELECT [B_勤怠締集計F].[企業CD]
      ,[M_企業].[企業名称]
      ,[B_勤怠締集計F].[適用区分]
      ,LEFT([B_勤怠締集計F].[年月],4) + RIGHT([B_勤怠締集計F].[年月],2) AS 年月YYYYMM
      ,[B_勤怠締集計F].[年月]
      ,[B_勤怠締集計F].[社員CD]
      ,[B_勤怠締集計F].[社員区分]
      ,CASE [B_勤怠締集計F].[社員区分] WHEN 0 THEN '社員' WHEN 1 THEN 'パート' WHEN 2 THEN 'アルバイト' ELSE '' END AS 社員区分名
      ,[B_勤怠締集計F].[氏名]
      ,[M_社員].[入社年月日]
      ,[M_社員].[退社年月日]
      ,[B_勤怠締集計F].[区分0件数] AS 通常回数
      ,[B_勤怠締集計F].[区分0時間] AS 通常時間
      ,[B_勤怠締集計F].[区分1件数] AS 休出回数
      ,[B_勤怠締集計F].[区分1時間] AS 休出時間
      ,[B_勤怠締集計F].[区分2件数] AS 公休回数
      ,[B_勤怠締集計F].[区分2時間] AS 公休時間
      ,[B_勤怠締集計F].[区分3件数] AS 有休回数
      ,[B_勤怠締集計F].[区分3時間] AS 有休時間
      ,[B_勤怠締集計F].[区分4件数] AS 代休回数
      ,[B_勤怠締集計F].[区分4時間] AS 代休時間
      ,[B_勤怠締集計F].[区分5件数] AS 欠勤回数
      ,[B_勤怠締集計F].[区分5時間] AS 欠勤時間
      ,[B_勤怠締集計F].[区分6件数] AS 忌引回数
      ,[B_勤怠締集計F].[区分6時間] AS 忌引時間
      ,[B_勤怠締集計F].[区分7件数] AS 勤務区分7回数
      ,[B_勤怠締集計F].[区分7時間] AS 勤務区分7時間
      ,[B_勤怠締集計F].[区分8件数] AS 勤務区分8回数
      ,[B_勤怠締集計F].[区分8時間] AS 勤務区分8時間
      ,[B_勤怠締集計F].[区分9件数] AS 勤務区分9回数
      ,[B_勤怠締集計F].[区分9時間] AS 勤務区分9時間
      ,[B_勤怠締集計F].[区分0件数] + [B_勤怠締集計F].[区分1件数]
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN [B_勤怠締集計F].[区分7件数] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN [B_勤怠締集計F].[区分8件数] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN [B_勤怠締集計F].[区分9件数] ELSE 0 END AS 出勤回数
      ,[B_勤怠締集計F].[区分0時間] + [B_勤怠締集計F].[区分1時間]
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN [B_勤怠締集計F].[区分7時間] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN [B_勤怠締集計F].[区分8時間] ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN [B_勤怠締集計F].[区分9時間] ELSE 0 END AS 出勤時間
      ,[B_勤怠締集計F].[実労働時間]
      ,[B_勤怠締集計F].[実労働時間] - [B_勤怠締集計F].[残業時間] AS 通常労働時間
      ,[B_勤怠締集計F].[単価1時間]
      ,[B_勤怠締集計F].[単価2時間]
      ,[B_勤怠締集計F].[単価3時間]
      ,[B_勤怠締集計F].[単価4時間]
      ,[B_勤怠締集計F].[単価1金額]
      ,[B_勤怠締集計F].[単価2金額]
      ,[B_勤怠締集計F].[単価3金額]
      ,[B_勤怠締集計F].[単価4金額]
      ,[B_勤怠締集計F].[残業金額]
      ,[B_勤怠締集計F].[休憩1時間]
      ,[B_勤怠締集計F].[休憩2時間]
      ,[B_勤怠締集計F].[休憩3時間]
      ,[B_勤怠締集計F].[残業時間]
      ,[B_勤怠締集計F].[普通残業時間]
      ,[B_勤怠締集計F].[単価1残業時間]
      ,[B_勤怠締集計F].[単価2残業時間]
      ,[B_勤怠締集計F].[単価3残業時間]
      ,[B_勤怠締集計F].[単価4残業時間]
      ,[B_勤怠締集計F].[深夜時間]
      ,[B_勤怠締集計F].[深夜残業時間]
      ,ISNULL(勤怠集計_休出.深夜残業時間, 0) AS 休日深夜残業時間
      ,ISNULL(勤怠集計_休出.残業時間, 0) AS 休出残業時間
      ,[B_勤怠締集計F].[早出時間]
      ,[B_勤怠締集計F].[遅刻時間]
      ,[B_勤怠締集計F].[早退時間]
      ,[B_勤怠締集計F].[人件費]
      ,[B_勤怠締集計F].[人件費累計]
      ,[B_勤怠締集計F].[基本単価]
      ,[B_勤怠締集計F].[単価1]
      ,[B_勤怠締集計F].[単価2]
      ,[B_勤怠締集計F].[単価3]
      ,[B_勤怠締集計F].[単価4]
      ,[B_勤怠締集計F].[新単価開始日]
      ,[B_勤怠締集計F].[新基本単価]
      ,[B_勤怠締集計F].[新単価1]
      ,[B_勤怠締集計F].[新単価2]
      ,[B_勤怠締集計F].[新単価3]
      ,[B_勤怠締集計F].[新単価4]
      ,[B_勤怠締集計F].[ﾏｽﾀ日給]
      ,[B_勤怠締集計F].[ﾏｽﾀ基本単価]
      ,[B_勤怠締集計F].[ﾏｽﾀ単価UP適用区分]
      ,[B_勤怠締集計F].[ﾏｽﾀ単価1]
      ,[B_勤怠締集計F].[ﾏｽﾀ単価2]
      ,[B_勤怠締集計F].[ﾏｽﾀ単価3]
      ,[B_勤怠締集計F].[ﾏｽﾀ単価4]
      ,[B_勤怠締集計F].[ﾏｽﾀ新日給]
      ,[B_勤怠締集計F].[ﾏｽﾀ新基本単価]
      ,[B_勤怠締集計F].[ﾏｽﾀ新単価UP適用区分]
      ,[B_勤怠締集計F].[ﾏｽﾀ新単価1]
      ,[B_勤怠締集計F].[ﾏｽﾀ新単価2]
      ,[B_勤怠締集計F].[ﾏｽﾀ新単価3]
      ,[B_勤怠締集計F].[ﾏｽﾀ新単価4]
      ,[B_勤怠締集計F].[ｶｳﾝﾄ1]
      ,[B_勤怠締集計F].[ｶｳﾝﾄ2]
      ,[B_勤怠締集計F].[ｶｳﾝﾄ3]
      ,[B_勤怠締集計F].[交通費]
      ,[B_勤怠締集計F].[応援元交通費]
      ,[B_勤怠締集計F].[応援先交通費]
      ,[B_勤怠締集計F].[ｶｳﾝﾄ金額1]
      ,[B_勤怠締集計F].[ｶｳﾝﾄ金額2]
      ,[B_勤怠締集計F].[ｶｳﾝﾄ金額3]
      ,(IsNull([B_勤怠締集計F].[ｶｳﾝﾄ金額1], 0) + IsNull([B_勤怠締集計F].[ｶｳﾝﾄ金額2], 0) + IsNull([B_勤怠締集計F].[ｶｳﾝﾄ金額3], 0)) AS ｶｳﾝﾄ金額合計
      ,[B_勤怠締集計F].[更新日付]
      ,[B_勤怠締集計F].[年月] + '/01' AS 年月日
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
  FROM [B_勤怠締集計F]
  LEFT JOIN [M_企業]
    ON [M_企業].[企業CD] = [B_勤怠締集計F].[企業CD]
  LEFT JOIN [M_社員]
    ON [M_社員].[企業CD] = [B_勤怠締集計F].[企業CD]
   AND [M_社員].[社員CD] = [B_勤怠締集計F].[社員CD]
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
    ON M_勤怠基本勤務区分設定7.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠締集計F].[企業CD])
   AND M_勤怠基本勤務区分設定7.[区分] = 7
  LEFT JOIN [M_勤怠基本勤務区分設定] AS M_勤怠基本勤務区分設定8
    ON M_勤怠基本勤務区分設定8.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠締集計F].[企業CD])
   AND M_勤怠基本勤務区分設定8.[区分] = 8
  LEFT JOIN [M_勤怠基本勤務区分設定] AS M_勤怠基本勤務区分設定9
    ON M_勤怠基本勤務区分設定9.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠締集計F].[企業CD])
   AND M_勤怠基本勤務区分設定9.区分 = 9
  LEFT JOIN
  (SELECT
       勤怠_休出.企業CD
      ,勤怠_休出.適用区分
      ,勤怠_休出.年月
      ,勤怠_休出.社員CD
      ,SUM(勤怠_休出.深夜残業時間) AS 深夜残業時間
      ,SUM(勤怠_休出.残業時間) AS 残業時間
   FROM
  (SELECT
       [B_勤怠F].[企業CD]
	   --■店舗設定（履歴）
      ,CASE
       WHEN EXISTS 
       (SELECT * FROM [M_単価時間設定_履歴]
        WHERE [企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
       AND [業態CD] = 0
       AND [店舗CD] = [B_勤怠F].[店舗CD]
       AND [適用開始日付] <= [B_勤怠F].[年月日]
       AND [適用終了日付] >= [B_勤怠F].[年月日]
       )
       THEN
       (CASE
        WHEN (ＳＰ１_履歴_店舗.[特殊日付FROM] <=ＳＰ１_履歴_店舗.[特殊日付TO] AND ＳＰ１_履歴_店舗.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ１_履歴_店舗.[特殊日付TO])
          OR (ＳＰ１_履歴_店舗.[特殊日付FROM] > ＳＰ１_履歴_店舗.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ１_履歴_店舗.[特殊日付FROM] OR ＳＰ１_履歴_店舗.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 3
        WHEN (ＳＰ２_履歴_店舗.[特殊日付FROM] <=ＳＰ２_履歴_店舗.[特殊日付TO] AND ＳＰ２_履歴_店舗.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ２_履歴_店舗.[特殊日付TO])
          OR (ＳＰ２_履歴_店舗.[特殊日付FROM] > ＳＰ２_履歴_店舗.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ２_履歴_店舗.[特殊日付FROM] OR ＳＰ２_履歴_店舗.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 4
        WHEN (ＳＰ３_履歴_店舗.[特殊日付FROM] <=ＳＰ３_履歴_店舗.[特殊日付TO] AND ＳＰ３_履歴_店舗.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ３_履歴_店舗.[特殊日付TO])
          OR (ＳＰ３_履歴_店舗.[特殊日付FROM] > ＳＰ３_履歴_店舗.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ３_履歴_店舗.[特殊日付FROM] OR ＳＰ３_履歴_店舗.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 5
        ELSE
        (CASE
         WHEN EXISTS (SELECT * FROM [M_祝祭日] WHERE [M_祝祭日].[年月日] = [B_勤怠F].[年月日]) AND 日祝_履歴_店舗.企業CD IS NOT NULL
		 THEN 2
         WHEN DATEPART(weekday, [B_勤怠F].[年月日])=1 AND 日祝_履歴_店舗.企業CD IS NOT NULL 
		 THEN 2
         WHEN DATEPART(weekday, [B_勤怠F].[年月日])=7 AND 土_履歴_店舗.企業CD IS NOT NULL 
		 THEN 1
         ELSE 0
         END
        )
        END
       )
	   --■業態設定（履歴）
       WHEN EXISTS 
       (SELECT * FROM [M_単価時間設定_履歴]
        WHERE [企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
       AND [業態CD] = [M_店舗].[業態CD]
       AND [店舗CD] = 0
       AND [適用開始日付] <= [B_勤怠F].[年月日]
       AND [適用終了日付] >= [B_勤怠F].[年月日]
       )
       THEN
       (CASE
        WHEN (ＳＰ１_履歴_業態.[特殊日付FROM] <=ＳＰ１_履歴_業態.[特殊日付TO] AND ＳＰ１_履歴_業態.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ１_履歴_業態.[特殊日付TO])
          OR (ＳＰ１_履歴_業態.[特殊日付FROM] > ＳＰ１_履歴_業態.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ１_履歴_業態.[特殊日付FROM] OR ＳＰ１_履歴_業態.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 3
        WHEN (ＳＰ２_履歴_業態.[特殊日付FROM] <=ＳＰ２_履歴_業態.[特殊日付TO] AND ＳＰ２_履歴_業態.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ２_履歴_業態.[特殊日付TO])
          OR (ＳＰ２_履歴_業態.[特殊日付FROM] > ＳＰ２_履歴_業態.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ２_履歴_業態.[特殊日付FROM] OR ＳＰ２_履歴_業態.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 4
        WHEN (ＳＰ３_履歴_業態.[特殊日付FROM] <=ＳＰ３_履歴_業態.[特殊日付TO] AND ＳＰ３_履歴_業態.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ３_履歴_業態.[特殊日付TO])
          OR (ＳＰ３_履歴_業態.[特殊日付FROM] > ＳＰ３_履歴_業態.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ３_履歴_業態.[特殊日付FROM] OR ＳＰ３_履歴_業態.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 5
        ELSE
        (CASE
         WHEN EXISTS (SELECT * FROM [M_祝祭日] WHERE [M_祝祭日].[年月日] = [B_勤怠F].[年月日]) AND 日祝_履歴_業態.企業CD IS NOT NULL
		 THEN 2
         WHEN DATEPART(weekday, [B_勤怠F].[年月日])=1 AND 日祝_履歴_業態.企業CD IS NOT NULL 
		 THEN 2
         WHEN DATEPART(weekday, [B_勤怠F].[年月日])=7 AND 土_履歴_業態.企業CD IS NOT NULL 
		 THEN 1
         ELSE 0
         END
        )
        END
       )
	   --■企業基本設定（履歴）
       WHEN EXISTS 
       (SELECT * FROM [M_単価時間設定_履歴]
        WHERE [企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
       AND [業態CD] = 0
       AND [店舗CD] = 0
       AND [適用開始日付] <= [B_勤怠F].[年月日]
       AND [適用終了日付] >= [B_勤怠F].[年月日]
       )
       THEN
       (CASE
        WHEN (ＳＰ１_履歴_企業.[特殊日付FROM] <=ＳＰ１_履歴_企業.[特殊日付TO] AND ＳＰ１_履歴_企業.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ１_履歴_企業.[特殊日付TO])
          OR (ＳＰ１_履歴_企業.[特殊日付FROM] > ＳＰ１_履歴_企業.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ１_履歴_企業.[特殊日付FROM] OR ＳＰ１_履歴_企業.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 3
        WHEN (ＳＰ２_履歴_企業.[特殊日付FROM] <=ＳＰ２_履歴_企業.[特殊日付TO] AND ＳＰ２_履歴_企業.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ２_履歴_企業.[特殊日付TO])
          OR (ＳＰ２_履歴_企業.[特殊日付FROM] > ＳＰ２_履歴_企業.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ２_履歴_企業.[特殊日付FROM] OR ＳＰ２_履歴_企業.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 4
        WHEN (ＳＰ３_履歴_企業.[特殊日付FROM] <=ＳＰ３_履歴_企業.[特殊日付TO] AND ＳＰ３_履歴_企業.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ３_履歴_企業.[特殊日付TO])
          OR (ＳＰ３_履歴_企業.[特殊日付FROM] > ＳＰ３_履歴_企業.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ３_履歴_企業.[特殊日付FROM] OR ＳＰ３_履歴_企業.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 5
        ELSE
        (CASE
         WHEN EXISTS (SELECT * FROM [M_祝祭日] WHERE [M_祝祭日].[年月日] = [B_勤怠F].[年月日]) AND 日祝_履歴_企業.企業CD IS NOT NULL
		 THEN 2
         WHEN DATEPART(weekday, [B_勤怠F].[年月日])=1 AND 日祝_履歴_企業.企業CD IS NOT NULL 
		 THEN 2
         WHEN DATEPART(weekday, [B_勤怠F].[年月日])=7 AND 土_履歴_企業.企業CD IS NOT NULL 
		 THEN 1
         ELSE 0
         END
        )
        END
       )
	   --■店舗設定
       WHEN EXISTS 
       (SELECT * FROM [M_単価時間設定]
        WHERE [企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
       AND [業態CD] = 0
       AND [店舗CD] = [B_勤怠F].[店舗CD]
       )
       THEN
       (CASE
        WHEN (ＳＰ１_店舗.[特殊日付FROM] <=ＳＰ１_店舗.[特殊日付TO] AND ＳＰ１_店舗.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ１_店舗.[特殊日付TO])
          OR (ＳＰ１_店舗.[特殊日付FROM] > ＳＰ１_店舗.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ１_店舗.[特殊日付FROM] OR ＳＰ１_店舗.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 3
        WHEN (ＳＰ２_店舗.[特殊日付FROM] <=ＳＰ２_店舗.[特殊日付TO] AND ＳＰ２_店舗.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ２_店舗.[特殊日付TO])
          OR (ＳＰ２_店舗.[特殊日付FROM] > ＳＰ２_店舗.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ２_店舗.[特殊日付FROM] OR ＳＰ２_店舗.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 4
        WHEN (ＳＰ３_店舗.[特殊日付FROM] <=ＳＰ３_店舗.[特殊日付TO] AND ＳＰ３_店舗.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ３_店舗.[特殊日付TO])
          OR (ＳＰ３_店舗.[特殊日付FROM] > ＳＰ３_店舗.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ３_店舗.[特殊日付FROM] OR ＳＰ３_店舗.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 5
        ELSE
        (CASE
         WHEN EXISTS (SELECT * FROM [M_祝祭日] WHERE [M_祝祭日].[年月日] = [B_勤怠F].[年月日]) AND 日祝_店舗.企業CD IS NOT NULL
		 THEN 2
         WHEN DATEPART(weekday, [B_勤怠F].[年月日])=1 AND 日祝_店舗.企業CD IS NOT NULL 
		 THEN 2
         WHEN DATEPART(weekday, [B_勤怠F].[年月日])=7 AND 土_店舗.企業CD IS NOT NULL 
		 THEN 1
         ELSE 0
         END
        )
        END
       )
	   --■業態設定
       WHEN EXISTS 
       (SELECT * FROM [M_単価時間設定]
        WHERE [企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
       AND [業態CD] = [M_店舗].[業態CD]
       AND [店舗CD] = 0
       )
       THEN
       (CASE
        WHEN (ＳＰ１_業態.[特殊日付FROM] <=ＳＰ１_業態.[特殊日付TO] AND ＳＰ１_業態.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ１_業態.[特殊日付TO])
          OR (ＳＰ１_業態.[特殊日付FROM] > ＳＰ１_業態.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ１_業態.[特殊日付FROM] OR ＳＰ１_業態.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 3
        WHEN (ＳＰ２_業態.[特殊日付FROM] <=ＳＰ２_業態.[特殊日付TO] AND ＳＰ２_業態.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ２_業態.[特殊日付TO])
          OR (ＳＰ２_業態.[特殊日付FROM] > ＳＰ２_業態.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ２_業態.[特殊日付FROM] OR ＳＰ２_業態.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 4
        WHEN (ＳＰ３_業態.[特殊日付FROM] <=ＳＰ３_業態.[特殊日付TO] AND ＳＰ３_業態.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ３_業態.[特殊日付TO])
          OR (ＳＰ３_業態.[特殊日付FROM] > ＳＰ３_業態.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ３_業態.[特殊日付FROM] OR ＳＰ３_業態.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 5
        ELSE
        (CASE
         WHEN EXISTS (SELECT * FROM [M_祝祭日] WHERE [M_祝祭日].[年月日] = [B_勤怠F].[年月日]) AND 日祝_業態.企業CD IS NOT NULL
		 THEN 2
         WHEN DATEPART(weekday, [B_勤怠F].[年月日])=1 AND 日祝_業態.企業CD IS NOT NULL 
		 THEN 2
         WHEN DATEPART(weekday, [B_勤怠F].[年月日])=7 AND 土_業態.企業CD IS NOT NULL 
		 THEN 1
         ELSE 0
         END
        )
        END
       )
	   --■企業基本設定
       WHEN EXISTS 
       (SELECT * FROM [M_単価時間設定]
        WHERE [企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
       AND [業態CD] = 0
       AND [店舗CD] = 0
       )
       THEN
       (CASE
        WHEN (ＳＰ１_企業.[特殊日付FROM] <=ＳＰ１_企業.[特殊日付TO] AND ＳＰ１_企業.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ１_企業.[特殊日付TO])
          OR (ＳＰ１_企業.[特殊日付FROM] > ＳＰ１_企業.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ１_企業.[特殊日付FROM] OR ＳＰ１_企業.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 3
        WHEN (ＳＰ２_企業.[特殊日付FROM] <=ＳＰ２_企業.[特殊日付TO] AND ＳＰ２_企業.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ２_企業.[特殊日付TO])
          OR (ＳＰ２_企業.[特殊日付FROM] > ＳＰ２_企業.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ２_企業.[特殊日付FROM] OR ＳＰ２_企業.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 4
        WHEN (ＳＰ３_企業.[特殊日付FROM] <=ＳＰ３_企業.[特殊日付TO] AND ＳＰ３_企業.[特殊日付FROM] <= RIGHT([B_勤怠F].[年月日],5) AND RIGHT([B_勤怠F].[年月日],5) <= ＳＰ３_企業.[特殊日付TO])
          OR (ＳＰ３_企業.[特殊日付FROM] > ＳＰ３_企業.[特殊日付TO] AND (RIGHT([B_勤怠F].[年月日],5) <= ＳＰ３_企業.[特殊日付FROM] OR ＳＰ３_企業.[特殊日付TO] <= RIGHT([B_勤怠F].[年月日],5)))
        THEN 5
        ELSE
        (CASE
         WHEN EXISTS (SELECT * FROM [M_祝祭日] WHERE [M_祝祭日].[年月日] = [B_勤怠F].[年月日]) AND 日祝_企業.企業CD IS NOT NULL
		 THEN 2
         WHEN DATEPART(weekday, [B_勤怠F].[年月日])=1 AND 日祝_企業.企業CD IS NOT NULL
		 THEN 2
         WHEN DATEPART(weekday, [B_勤怠F].[年月日])=7 AND 土_企業.企業CD IS NOT NULL
		 THEN 1
         ELSE 0
         END
        )
        END
       )
       ELSE 0
/*		--■単価時間設定（勤怠基本）がない場合は"0"とする（※この条件になることはないはず）
        (CASE
         WHEN EXISTS (SELECT * FROM [M_祝祭日] WHERE [M_祝祭日].[年月日] = [B_勤怠F].[年月日]) THEN 2
         WHEN DATEPART(weekday, [B_勤怠F].[年月日])=1 THEN 2
         WHEN DATEPART(weekday, [B_勤怠F].[年月日])=7 THEN 1
         ELSE 0
         END
        )
*/
       END AS 適用区分
      ,CASE WHEN (CASE [M_社員].[社員区分] WHEN 0 THEN [M_勤怠基本].[月度ﾌﾗｸﾞ] ELSE [M_勤怠基本].[月度ﾌﾗｸﾞPA] END) = 1
       THEN
       (CASE WHEN DATEPART(day,[B_勤怠F].[年月日]) <= (CASE [M_社員].[社員区分] WHEN 0 THEN [M_勤怠基本].[締日] ELSE [M_勤怠基本].[締日PA] END)
        THEN LEFT([B_勤怠F].[年月日], 7)
        ELSE LEFT(CONVERT(varchar, DATEADD(month, 1, [B_勤怠F].[年月日]), 111), 7)
        END)
       ELSE
       (CASE WHEN DATEPART(day,[B_勤怠F].[年月日]) > (CASE [M_社員].[社員区分] WHEN 0 THEN [M_勤怠基本].[締日] ELSE [M_勤怠基本].[締日PA] END)
               OR (CASE [M_社員].[社員区分] WHEN 0 THEN [M_勤怠基本].[締日] ELSE [M_勤怠基本].[締日PA] END) = 99
        THEN LEFT([B_勤怠F].[年月日], 7)
        ELSE LEFT(CONVERT(varchar, DATEADD(month, -1, [B_勤怠F].[年月日]), 111), 7)
        END)
       END AS 年月
      ,[B_勤怠F].[社員CD]
      ,[B_勤怠F].[深夜残業時間]
      ,[B_勤怠F].[残業時間]
   FROM [B_勤怠F]
   INNER JOIN [M_社員]
      ON [M_社員].[企業CD] = [B_勤怠F].[企業CD]
     AND [M_社員].[社員CD] = [B_勤怠F].[社員CD]
   INNER JOIN [M_店舗]
      ON [M_店舗].[企業CD] = [B_勤怠F].[企業CD]
     AND [M_店舗].[店舗CD] = [B_勤怠F].[店舗CD]
    LEFT JOIN [M_企業修正] AS FC判定用企業修正
      ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]
     AND FC判定用企業修正.FC店舗設定 = 1
    LEFT JOIN [M_勤怠基本]
      ON [M_勤怠基本].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
    LEFT JOIN [M_単価時間設定] AS ＳＰ１_店舗
      ON ＳＰ１_店舗.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ１_店舗.[業態CD] = 0
     AND ＳＰ１_店舗.[店舗CD] = [B_勤怠F].[店舗CD]
     AND ＳＰ１_店舗.[適用区分] = 3
    LEFT JOIN [M_単価時間設定] AS ＳＰ２_店舗
      ON ＳＰ２_店舗.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ２_店舗.[業態CD] = 0
     AND ＳＰ２_店舗.[店舗CD] = [B_勤怠F].[店舗CD]
     AND ＳＰ２_店舗.[適用区分] = 4
    LEFT JOIN [M_単価時間設定] AS ＳＰ３_店舗
      ON ＳＰ３_店舗.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ３_店舗.[業態CD] = 0
     AND ＳＰ３_店舗.[店舗CD] = [B_勤怠F].[店舗CD]
     AND ＳＰ３_店舗.[適用区分] = 5
    LEFT JOIN [M_単価時間設定] AS ＳＰ１_業態
      ON ＳＰ１_業態.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ１_業態.[業態CD] = [M_店舗].[業態CD]
     AND ＳＰ１_業態.[店舗CD] = 0
     AND ＳＰ１_業態.[適用区分] = 3
    LEFT JOIN [M_単価時間設定] AS ＳＰ２_業態
      ON ＳＰ２_業態.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ２_業態.[業態CD] = [M_店舗].[業態CD]
     AND ＳＰ２_業態.[店舗CD] = 0
     AND ＳＰ２_業態.[適用区分] = 4
    LEFT JOIN [M_単価時間設定] AS ＳＰ３_業態
      ON ＳＰ３_業態.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ３_業態.[業態CD] = [M_店舗].[業態CD]
     AND ＳＰ３_業態.[店舗CD] = 0
     AND ＳＰ３_業態.[適用区分] = 5
    LEFT JOIN [M_単価時間設定] AS ＳＰ１_企業
      ON ＳＰ１_企業.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ１_企業.[業態CD] = 0
     AND ＳＰ１_企業.[店舗CD] = 0
     AND ＳＰ１_企業.[適用区分] = 3
    LEFT JOIN [M_単価時間設定] AS ＳＰ２_企業
      ON ＳＰ２_企業.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ２_企業.[業態CD] = 0
     AND ＳＰ２_企業.[店舗CD] = 0
     AND ＳＰ２_企業.[適用区分] = 4
    LEFT JOIN [M_単価時間設定] AS ＳＰ３_企業
      ON ＳＰ３_企業.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ３_企業.[業態CD] = 0
     AND ＳＰ３_企業.[店舗CD] = 0
     AND ＳＰ３_企業.[適用区分] = 5
    LEFT JOIN [M_単価時間設定_履歴] AS ＳＰ１_履歴_店舗
      ON ＳＰ１_履歴_店舗.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ１_履歴_店舗.[業態CD] = 0
     AND ＳＰ１_履歴_店舗.[店舗CD] = [B_勤怠F].[店舗CD]
     AND ＳＰ１_履歴_店舗.[適用開始日付] <= [B_勤怠F].[年月日]
     AND ＳＰ１_履歴_店舗.[適用終了日付] >= [B_勤怠F].[年月日]
     AND ＳＰ１_履歴_店舗.[適用区分] = 3
    LEFT JOIN [M_単価時間設定_履歴] AS ＳＰ２_履歴_店舗
      ON ＳＰ２_履歴_店舗.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ２_履歴_店舗.[業態CD] = 0
     AND ＳＰ２_履歴_店舗.[店舗CD] = [B_勤怠F].[店舗CD]
     AND ＳＰ２_履歴_店舗.[適用開始日付] <= [B_勤怠F].[年月日]
     AND ＳＰ２_履歴_店舗.[適用終了日付] >= [B_勤怠F].[年月日]
     AND ＳＰ２_履歴_店舗.[適用区分] = 4
    LEFT JOIN [M_単価時間設定_履歴] AS ＳＰ３_履歴_店舗
      ON ＳＰ３_履歴_店舗.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ３_履歴_店舗.[業態CD] = 0
     AND ＳＰ３_履歴_店舗.[店舗CD] = [B_勤怠F].[店舗CD]
     AND ＳＰ３_履歴_店舗.[適用開始日付] <= [B_勤怠F].[年月日]
     AND ＳＰ３_履歴_店舗.[適用終了日付] >= [B_勤怠F].[年月日]
     AND ＳＰ３_履歴_店舗.[適用区分] = 5
    LEFT JOIN [M_単価時間設定_履歴] AS ＳＰ１_履歴_業態
      ON ＳＰ１_履歴_業態.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ１_履歴_業態.[業態CD] = [M_店舗].[業態CD]
     AND ＳＰ１_履歴_業態.[店舗CD] = 0
     AND ＳＰ１_履歴_業態.[適用開始日付] <= [B_勤怠F].[年月日]
     AND ＳＰ１_履歴_業態.[適用終了日付] >= [B_勤怠F].[年月日]
     AND ＳＰ１_履歴_業態.[適用区分] = 3
    LEFT JOIN [M_単価時間設定_履歴] AS ＳＰ２_履歴_業態
      ON ＳＰ２_履歴_業態.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ２_履歴_業態.[業態CD] = [M_店舗].[業態CD]
     AND ＳＰ２_履歴_業態.[店舗CD] = 0
     AND ＳＰ２_履歴_業態.[適用開始日付] <= [B_勤怠F].[年月日]
     AND ＳＰ２_履歴_業態.[適用終了日付] >= [B_勤怠F].[年月日]
     AND ＳＰ２_履歴_業態.[適用区分] = 4
    LEFT JOIN [M_単価時間設定_履歴] AS ＳＰ３_履歴_業態
      ON ＳＰ３_履歴_業態.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ３_履歴_業態.[業態CD] = [M_店舗].[業態CD]
     AND ＳＰ３_履歴_業態.[店舗CD] = 0
     AND ＳＰ３_履歴_業態.[適用開始日付] <= [B_勤怠F].[年月日]
     AND ＳＰ３_履歴_業態.[適用終了日付] >= [B_勤怠F].[年月日]
     AND ＳＰ３_履歴_業態.[適用区分] = 5
    LEFT JOIN [M_単価時間設定_履歴] AS ＳＰ１_履歴_企業
      ON ＳＰ１_履歴_企業.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ１_履歴_企業.[業態CD] = 0
     AND ＳＰ１_履歴_企業.[店舗CD] = 0
     AND ＳＰ１_履歴_企業.[適用開始日付] <= [B_勤怠F].[年月日]
     AND ＳＰ１_履歴_企業.[適用終了日付] >= [B_勤怠F].[年月日]
     AND ＳＰ１_履歴_企業.[適用区分] = 3
    LEFT JOIN [M_単価時間設定_履歴] AS ＳＰ２_履歴_企業
      ON ＳＰ２_履歴_企業.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ２_履歴_企業.[業態CD] = 0
     AND ＳＰ２_履歴_企業.[店舗CD] = 0
     AND ＳＰ２_履歴_企業.[適用開始日付] <= [B_勤怠F].[年月日]
     AND ＳＰ２_履歴_企業.[適用終了日付] >= [B_勤怠F].[年月日]
     AND ＳＰ２_履歴_企業.[適用区分] = 4
    LEFT JOIN [M_単価時間設定_履歴] AS ＳＰ３_履歴_企業
      ON ＳＰ３_履歴_企業.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND ＳＰ３_履歴_企業.[業態CD] = 0
     AND ＳＰ３_履歴_企業.[店舗CD] = 0
     AND ＳＰ３_履歴_企業.[適用開始日付] <= [B_勤怠F].[年月日]
     AND ＳＰ３_履歴_企業.[適用終了日付] >= [B_勤怠F].[年月日]
     AND ＳＰ３_履歴_企業.[適用区分] = 5

    LEFT JOIN [M_単価時間設定] AS 土_店舗
      ON 土_店舗.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND 土_店舗.[業態CD] = 0
     AND 土_店舗.[店舗CD] = [B_勤怠F].[店舗CD]
     AND 土_店舗.[適用区分] = 1
    LEFT JOIN [M_単価時間設定] AS 日祝_店舗
      ON 日祝_店舗.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND 日祝_店舗.[業態CD] = 0
     AND 日祝_店舗.[店舗CD] = [B_勤怠F].[店舗CD]
     AND 日祝_店舗.[適用区分] = 2
    LEFT JOIN [M_単価時間設定] AS 土_業態
      ON 土_業態.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND 土_業態.[業態CD] = [M_店舗].[業態CD]
     AND 土_業態.[店舗CD] = 0
     AND 土_業態.[適用区分] = 1
    LEFT JOIN [M_単価時間設定] AS 日祝_業態
      ON 日祝_業態.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND 日祝_業態.[業態CD] = [M_店舗].[業態CD]
     AND 日祝_業態.[店舗CD] = 0
     AND 日祝_業態.[適用区分] = 2
    LEFT JOIN [M_単価時間設定] AS 土_企業
      ON 土_企業.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND 土_企業.[業態CD] = 0
     AND 土_企業.[店舗CD] = 0
     AND 土_企業.[適用区分] = 1
    LEFT JOIN [M_単価時間設定] AS 日祝_企業
      ON 日祝_企業.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND 日祝_企業.[業態CD] = 0
     AND 日祝_企業.[店舗CD] = 0
     AND 日祝_企業.[適用区分] = 2
	     LEFT JOIN [M_単価時間設定_履歴] AS 土_履歴_店舗
      ON 土_履歴_店舗.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND 土_履歴_店舗.[業態CD] = 0
     AND 土_履歴_店舗.[店舗CD] = [B_勤怠F].[店舗CD]
     AND 土_履歴_店舗.[適用開始日付] <= [B_勤怠F].[年月日]
     AND 土_履歴_店舗.[適用終了日付] >= [B_勤怠F].[年月日]
     AND 土_履歴_店舗.[適用区分] = 1
    LEFT JOIN [M_単価時間設定_履歴] AS 日祝_履歴_店舗
      ON 日祝_履歴_店舗.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND 日祝_履歴_店舗.[業態CD] = 0
     AND 日祝_履歴_店舗.[店舗CD] = [B_勤怠F].[店舗CD]
     AND 日祝_履歴_店舗.[適用開始日付] <= [B_勤怠F].[年月日]
     AND 日祝_履歴_店舗.[適用終了日付] >= [B_勤怠F].[年月日]
     AND 日祝_履歴_店舗.[適用区分] = 2
    LEFT JOIN [M_単価時間設定_履歴] AS 土_履歴_業態
      ON 土_履歴_業態.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND 土_履歴_業態.[業態CD] = [M_店舗].[業態CD]
     AND 土_履歴_業態.[店舗CD] = 0
     AND 土_履歴_業態.[適用開始日付] <= [B_勤怠F].[年月日]
     AND 土_履歴_業態.[適用終了日付] >= [B_勤怠F].[年月日]
     AND 土_履歴_業態.[適用区分] = 1
    LEFT JOIN [M_単価時間設定_履歴] AS 日祝_履歴_業態
      ON 日祝_履歴_業態.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND 日祝_履歴_業態.[業態CD] = [M_店舗].[業態CD]
     AND 日祝_履歴_業態.[店舗CD] = 0
     AND 日祝_履歴_業態.[適用開始日付] <= [B_勤怠F].[年月日]
     AND 日祝_履歴_業態.[適用終了日付] >= [B_勤怠F].[年月日]
     AND 日祝_履歴_業態.[適用区分] = 2
    LEFT JOIN [M_単価時間設定_履歴] AS 土_履歴_企業
      ON 土_履歴_企業.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND 土_履歴_企業.[業態CD] = 0
     AND 土_履歴_企業.[店舗CD] = 0
     AND 土_履歴_企業.[適用開始日付] <= [B_勤怠F].[年月日]
     AND 土_履歴_企業.[適用終了日付] >= [B_勤怠F].[年月日]
     AND 土_履歴_企業.[適用区分] = 1
    LEFT JOIN [M_単価時間設定_履歴] AS 日祝_履歴_企業
      ON 日祝_履歴_企業.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [B_勤怠F].[企業CD])
     AND 日祝_履歴_企業.[業態CD] = 0
     AND 日祝_履歴_企業.[店舗CD] = 0
     AND 日祝_履歴_企業.[適用開始日付] <= [B_勤怠F].[年月日]
     AND 日祝_履歴_企業.[適用終了日付] >= [B_勤怠F].[年月日]
     AND 日祝_履歴_企業.[適用区分] = 2

   WHERE [B_勤怠F].[勤務区分] = 1
  ) AS 勤怠_休出
  GROUP BY
       勤怠_休出.企業CD
      ,勤怠_休出.適用区分
      ,勤怠_休出.年月
      ,勤怠_休出.社員CD
  ) AS 勤怠集計_休出
    ON 勤怠集計_休出.企業CD = [B_勤怠締集計F].[企業CD]
   AND 勤怠集計_休出.適用区分 = [B_勤怠締集計F].[適用区分]
   AND 勤怠集計_休出.年月 = [B_勤怠締集計F].[年月]
   AND 勤怠集計_休出.社員CD = [B_勤怠締集計F].[社員CD]


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
