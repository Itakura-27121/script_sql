if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VTB_給与連携DL_勤怠集計_年月]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VTB_給与連携DL_勤怠集計_年月]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--*************************************************************
--****** オブジェクト : [VTB_給与連携DL_勤怠集計_年月]
--****** 更新履歴     : Rev 11.12.9  No.303 新勤怠管理 by 吉村
--******              : Rev 12.10.24 FC判定処理追加、[月変形超過時間]の追加 by 吉村
--******              : Rev 12.11.27 人件費累計の修正 by 吉村
--******              : Rev 12.12.20 項目に"入社年月日"を追加 by 神田
--******              : Rev 13.4.10  [休出深夜残業時間]の追加 by 吉村
--******              : Rev 14.5.7 [休出残業時間]の対応 by 高木
--******              : Rev 14.8.6  [ｶｳﾝﾄ金額合計]の追加 by 内田
--******              : Rev 16.10.24 No.16_018 アマノタイムプロ連携(#240) by 藤本
--******              : Rev 20.11.10 No.108 勤怠データダウンロードのパターン項目追加（s-1035） by 松尾
--*************************************************************

CREATE VIEW VTB_給与連携DL_勤怠集計_年月

AS

SELECT [W_DL_B_勤怠締集計F].SESSIONID
      ,[W_DL_B_勤怠締集計F].[作成日時]
      ,[W_DL_B_勤怠締集計F].[サーバー名]
      ,[W_DL_B_勤怠締集計F].[企業CD]
      ,[M_企業].[企業名称]
      ,LEFT([W_DL_B_勤怠締集計F].[年月],4) + RIGHT([W_DL_B_勤怠締集計F].[年月],2) AS 年月YYYYMM
      ,[W_DL_B_勤怠締集計F].[年月]
      ,[W_DL_B_勤怠締集計F].[社員CD]
      ,[W_DL_B_勤怠締集計F].[社員区分]
      ,CASE [W_DL_B_勤怠締集計F].[社員区分] WHEN 0 THEN '社員' WHEN 1 THEN 'パート' WHEN 2 THEN 'アルバイト' ELSE '' END AS 社員区分名
      ,[W_DL_B_勤怠締集計F].[氏名]
      ,[M_社員].[入社年月日]
      ,[M_社員].[退社年月日]
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分0件数], 0)) AS 通常回数
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分0時間], 0)) AS 通常時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分1件数], 0)) AS 休出回数
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分1時間], 0)) AS 休出時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分2件数], 0)) AS 公休回数
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分2時間], 0)) AS 公休時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分3件数], 0)) AS 有休回数
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分3時間], 0)) AS 有休時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分4件数], 0)) AS 代休回数
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分4時間], 0)) AS 代休時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分5件数], 0)) AS 欠勤回数
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分5時間], 0)) AS 欠勤時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分6件数], 0)) AS 忌引回数
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分6時間], 0)) AS 忌引時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分7件数], 0)) AS 勤務区分7回数
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分7時間], 0)) AS 勤務区分7時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分8件数], 0)) AS 勤務区分8回数
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分8時間], 0)) AS 勤務区分8時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分9件数], 0)) AS 勤務区分9回数
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分9時間], 0)) AS 勤務区分9時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分0件数], 0) + ISNULL([W_DL_B_勤怠締集計F].[区分1件数], 0)
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN ISNULL([W_DL_B_勤怠締集計F].[区分7件数], 0) ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN ISNULL([W_DL_B_勤怠締集計F].[区分8件数], 0) ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN ISNULL([W_DL_B_勤怠締集計F].[区分9件数], 0) ELSE 0 END) AS 出勤回数
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[区分0時間], 0) + ISNULL([W_DL_B_勤怠締集計F].[区分1時間], 0)
         + CASE WHEN M_勤怠基本勤務区分設定7.[種別] = 0 THEN ISNULL([W_DL_B_勤怠締集計F].[区分7時間], 0) ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定8.[種別] = 0 THEN ISNULL([W_DL_B_勤怠締集計F].[区分8時間], 0) ELSE 0 END
         + CASE WHEN M_勤怠基本勤務区分設定9.[種別] = 0 THEN ISNULL([W_DL_B_勤怠締集計F].[区分9時間], 0) ELSE 0 END) AS 出勤時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[実労働時間], 0)) AS 実労働時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[実労働時間], 0) - ISNULL([W_DL_B_勤怠締集計F].[残業時間], 0)) AS 通常労働時間
      ,(CASE WHEN
        (CASE WHEN [W_DL_B_勤怠締集計F].[社員区分] = 0
         THEN ISNULL(店舗変形詳細.[労基限度_社員労働時間_週_月年換算], ISNULL([M_企業変形詳細].[労基限度_社員労働時間_週_月年換算], 0))
         ELSE ISNULL(店舗変形詳細.[労基限度_PA労働時間_週_月年換算], ISNULL([M_企業変形詳細].[労基限度_PA労働時間_週_月年換算], 0))
         END) = 0
        THEN 0
        ELSE
        (CASE WHEN [W_DL_B_勤怠締集計F].[社員区分] = 0
         THEN
         (CASE WHEN SUM(ISNULL([W_DL_B_勤怠締集計F].[実労働時間], 0)) >
          ISNULL(店舗変形詳細.[労基限度_社員労働時間_週_月年換算], ISNULL([M_企業変形詳細].[労基限度_社員労働時間_週_月年換算], 0)) *
          (CASE WHEN [M_勤怠基本].[締日] = 99
           THEN DATEDIFF(day, [W_DL_B_勤怠締集計F].[年月]+'/01', DATEADD(month, 1, [W_DL_B_勤怠締集計F].[年月]+'/01'))
           ELSE
           (CASE WHEN [M_勤怠基本].[月度ﾌﾗｸﾞ] = 0
            THEN DATEDIFF(day, [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR), DATEADD(month, 1, [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR)))
            ELSE DATEDIFF(day, DATEADD(month, -1, [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR)), [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR))
            END)
           END) / 7
          THEN SUM(ISNULL([W_DL_B_勤怠締集計F].[実労働時間], 0)) -
          ISNULL(店舗変形詳細.[労基限度_社員労働時間_週_月年換算], ISNULL([M_企業変形詳細].[労基限度_社員労働時間_週_月年換算], 0)) *
          (CASE WHEN [M_勤怠基本].[締日] = 99
           THEN DATEDIFF(day, [W_DL_B_勤怠締集計F].[年月]+'/01', DATEADD(month, 1, [W_DL_B_勤怠締集計F].[年月]+'/01'))
           ELSE
           (CASE WHEN [M_勤怠基本].[月度ﾌﾗｸﾞ] = 0
            THEN DATEDIFF(day, [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR), DATEADD(month, 1, [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR)))
            ELSE DATEDIFF(day, DATEADD(month, -1, [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR)), [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR))
            END)
           END) / 7
          ELSE 0
          END)
         ELSE
         (CASE WHEN SUM(ISNULL([W_DL_B_勤怠締集計F].[実労働時間], 0)) >
          ISNULL(店舗変形詳細.[労基限度_社員労働時間_週_月年換算], ISNULL([M_企業変形詳細].[労基限度_社員労働時間_週_月年換算], 0)) *
          (CASE WHEN [M_勤怠基本].[締日PA] = 99
           THEN DATEDIFF(day, [W_DL_B_勤怠締集計F].[年月]+'/01', DATEADD(month, 1, [W_DL_B_勤怠締集計F].[年月]+'/01'))
           ELSE
           (CASE WHEN [M_勤怠基本].[月度ﾌﾗｸﾞPA] = 0
            THEN DATEDIFF(day, [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR), DATEADD(month, 1, [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR)))
            ELSE DATEDIFF(day, DATEADD(month, -1, [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR)), [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR))
            END)
           END) / 7
          THEN SUM(ISNULL([W_DL_B_勤怠締集計F].[実労働時間], 0)) -
          ISNULL(店舗変形詳細.[労基限度_社員労働時間_週_月年換算], ISNULL([M_企業変形詳細].[労基限度_社員労働時間_週_月年換算], 0)) *
          (CASE WHEN [M_勤怠基本].[締日PA] = 99
           THEN DATEDIFF(day, [W_DL_B_勤怠締集計F].[年月]+'/01', DATEADD(month, 1, [W_DL_B_勤怠締集計F].[年月]+'/01'))
           ELSE
           (CASE WHEN [M_勤怠基本].[月度ﾌﾗｸﾞPA] = 0
            THEN DATEDIFF(day, [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR), DATEADD(month, 1, [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR)))
            ELSE DATEDIFF(day, DATEADD(month, -1, [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR)), [W_DL_B_勤怠締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR))
            END)
           END) / 7
          ELSE 0
          END)
         END)
        END
       ) AS [月変形超過時間]
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[単価1時間], 0)) AS 単価1時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[単価2時間], 0)) AS 単価2時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[単価3時間], 0)) AS 単価3時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[単価4時間], 0)) AS 単価4時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[単価1金額], 0)) AS 単価1金額
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[単価2金額], 0)) AS 単価2金額
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[単価3金額], 0)) AS 単価3金額
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[単価4金額], 0)) AS 単価4金額
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[残業金額], 0)) AS 残業金額
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[休憩1時間], 0)) AS 休憩1時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[休憩2時間], 0)) AS 休憩2時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[休憩3時間], 0)) AS 休憩3時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[残業時間], 0)) AS 残業時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[普通残業時間], 0)) AS 普通残業時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[単価1残業時間], 0)) AS 単価1残業時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[単価2残業時間], 0)) AS 単価2残業時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[単価3残業時間], 0)) AS 単価3残業時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[単価4残業時間], 0)) AS 単価4残業時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[深夜時間], 0)) AS 深夜時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[深夜残業時間], 0)) AS 深夜残業時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[休出深夜残業時間], 0)) AS 休出深夜残業時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[休出残業時間], 0)) AS 休出残業時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[早出時間], 0)) AS 早出時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[遅刻時間], 0)) AS 遅刻時間
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[早退時間], 0)) AS 早退時間
      ,(CASE WHEN (SUM(ISNULL([W_DL_B_勤怠締集計F].[残業時間], 0)) - 60) > 0 THEN (SUM(ISNULL([W_DL_B_勤怠締集計F].[残業時間], 0)) - 60) ELSE 0 END) AS [60時間超残業]
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[人件費], 0)) AS 人件費
      ,ISNULL(勤怠締集計_累計.[人件費累計], 0) AS 人件費累計
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[ｶｳﾝﾄ1], 0)) AS ｶｳﾝﾄ1
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[ｶｳﾝﾄ2], 0)) AS ｶｳﾝﾄ2
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[ｶｳﾝﾄ3], 0)) AS ｶｳﾝﾄ3
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[交通費], 0)) AS 交通費
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[応援元交通費], 0)) AS 応援元交通費
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[応援先交通費], 0)) AS 応援先交通費
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[ｶｳﾝﾄ金額1], 0)) AS ｶｳﾝﾄ金額1
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[ｶｳﾝﾄ金額2], 0)) AS ｶｳﾝﾄ金額2
      ,SUM(ISNULL([W_DL_B_勤怠締集計F].[ｶｳﾝﾄ金額3], 0)) AS ｶｳﾝﾄ金額3
      ,SUM(IsNull([W_DL_B_勤怠締集計F].[ｶｳﾝﾄ金額1], 0) + IsNull([W_DL_B_勤怠締集計F].[ｶｳﾝﾄ金額2], 0) + IsNull([W_DL_B_勤怠締集計F].[ｶｳﾝﾄ金額3], 0)) AS ｶｳﾝﾄ金額合計
      ,[W_DL_B_勤怠締集計F].[年月] + '/01' AS 年月日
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
  FROM [W_DL_B_勤怠締集計F]
  LEFT JOIN [M_企業]
    ON [M_企業].[企業CD] = [W_DL_B_勤怠締集計F].[企業CD]
  LEFT JOIN [M_社員]
    ON [M_社員].[企業CD] = [W_DL_B_勤怠締集計F].[企業CD]
   AND [M_社員].[社員CD] = [W_DL_B_勤怠締集計F].[社員CD]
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
    ON M_勤怠基本勤務区分設定7.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [W_DL_B_勤怠締集計F].[企業CD])
   AND M_勤怠基本勤務区分設定7.[区分] = 7
  LEFT JOIN [M_勤怠基本勤務区分設定] AS M_勤怠基本勤務区分設定8
    ON M_勤怠基本勤務区分設定8.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [W_DL_B_勤怠締集計F].[企業CD])
   AND M_勤怠基本勤務区分設定8.[区分] = 8
  LEFT JOIN [M_勤怠基本勤務区分設定] AS M_勤怠基本勤務区分設定9
    ON M_勤怠基本勤務区分設定9.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [W_DL_B_勤怠締集計F].[企業CD])
   AND M_勤怠基本勤務区分設定9.区分 = 9
  LEFT JOIN [M_勤怠基本]
    ON [M_勤怠基本].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [W_DL_B_勤怠締集計F].[企業CD])
  LEFT JOIN [M_企業変形]
    ON [M_企業変形].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [W_DL_B_勤怠締集計F].[企業CD])
  LEFT JOIN [M_企業変形詳細]
    ON [M_企業変形詳細].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [W_DL_B_勤怠締集計F].[企業CD])
   AND [M_企業変形詳細].[店舗CD] = 0
  LEFT JOIN [M_企業変形詳細] AS 店舗変形詳細
    ON 店舗変形詳細.[企業CD] = [W_DL_B_勤怠締集計F].[企業CD]
   AND 店舗変形詳細.[店舗CD] = [M_社員].[店舗CD]
  LEFT JOIN 
  (SELECT
   BASE_TBL.[SESSIONID]
  ,BASE_TBL.[作成日時]
  ,BASE_TBL.[企業CD]
  ,BASE_TBL.[年月]
  ,BASE_TBL.[社員CD]
  ,SUM(ISNULL(SUM_TBL.人件費, 0)) AS 人件費累計
   FROM (SELECT DISTINCT [SESSIONID], [作成日時], [企業CD],[年月],[社員CD] FROM [W_DL_B_勤怠締集計F]) AS BASE_TBL
   LEFT JOIN
   (SELECT [SESSIONID], [作成日時], [企業CD],[年月],[社員CD],SUM([人件費]) AS 人件費 FROM [W_DL_B_勤怠締集計F] GROUP BY [SESSIONID], [作成日時], [企業CD],[年月],[社員CD]
   ) AS SUM_TBL
     ON SUM_TBL.[SESSIONID] = BASE_TBL.[SESSIONID]
	AND SUM_TBL.[作成日時] = BASE_TBL.[作成日時]
	AND SUM_TBL.[企業CD] = BASE_TBL.[企業CD]
    AND SUM_TBL.[年月] >= LEFT(BASE_TBL.[年月], 4) + '/01'
    AND SUM_TBL.[年月] <= BASE_TBL.[年月]
    AND SUM_TBL.[社員CD] = BASE_TBL.[社員CD]
   GROUP BY
    BASE_TBL.[SESSIONID]
   ,BASE_TBL.[作成日時]
   ,BASE_TBL.[企業CD]
   ,BASE_TBL.[年月]
   ,BASE_TBL.[社員CD]
  ) AS 勤怠締集計_累計
    ON 勤怠締集計_累計.[SESSIONID] = [W_DL_B_勤怠締集計F].[SESSIONID]
   AND 勤怠締集計_累計.[作成日時] = [W_DL_B_勤怠締集計F].[作成日時]
   AND 勤怠締集計_累計.[企業CD] = [W_DL_B_勤怠締集計F].[企業CD]
   AND 勤怠締集計_累計.[年月] = [W_DL_B_勤怠締集計F].[年月]
   AND 勤怠締集計_累計.[社員CD] = [W_DL_B_勤怠締集計F].[社員CD]
 GROUP BY [W_DL_B_勤怠締集計F].SESSIONID
      ,[W_DL_B_勤怠締集計F].[作成日時]
      ,[W_DL_B_勤怠締集計F].[サーバー名]
      ,[W_DL_B_勤怠締集計F].[企業CD]
      ,[M_企業].[企業名称]
      ,[W_DL_B_勤怠締集計F].[年月]
      ,[W_DL_B_勤怠締集計F].[社員CD]
      ,[W_DL_B_勤怠締集計F].[社員区分]
      ,[W_DL_B_勤怠締集計F].[氏名]
      ,[M_社員].[入社年月日]
      ,[M_社員].[退社年月日]
      ,[M_社員].[店舗CD]
      ,[M_店舗].[店舗名称]
      ,[M_社員].[部署CD]
      ,[M_部署].[部署名称]
      ,[M_店舗].[地区CD]
      ,[M_地区].[地区名称]
      ,[M_店舗].[業態CD]
      ,[M_業態].[業態名称]
      ,[M_社員].[給与区分]
      ,[M_社員].[管理区分]
      ,管理区分1.[管理区分名称]
      ,[M_社員].[管理区分2]
      ,管理区分2.[管理区分名称]
      ,[M_社員].[管理区分3]
      ,管理区分3.[管理区分名称]
      ,[M_勤怠基本].[締日]
      ,[M_勤怠基本].[月度ﾌﾗｸﾞ]
      ,[M_勤怠基本].[締日PA]
      ,[M_勤怠基本].[月度ﾌﾗｸﾞPA]
      ,[M_企業変形詳細].[労基限度_社員労働時間_週_月年換算]
      ,[M_企業変形詳細].[労基限度_PA労働時間_週_月年換算]
      ,店舗変形詳細.[労基限度_社員労働時間_週_月年換算]
      ,店舗変形詳細.[労基限度_PA労働時間_週_月年換算]
      ,勤怠締集計_累計.[人件費累計]


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
