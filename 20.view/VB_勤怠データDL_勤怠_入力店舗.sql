if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_勤怠データDL_勤怠_入力店舗]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VB_勤怠データDL_勤怠_入力店舗]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VB_勤怠データDL_勤怠_入力店舗]
 *  備考        : VTB_給与連携DL_勤怠_入力店舗の勤怠DB版
 *              : 以下の項目はVTB_給与連携DL_勤怠_入力店舗の互換用
 *              : ・遅刻時間（元々０固定）
 *              : ・早退時間（元々０固定）
 *              : ・交通費ｻﾌﾞ（元々０固定）
 *              : ・月給人件費（人件費に統合された）
 *              : ・支給額（人件費と同じ）
 *              : ★メモ★
 *              : メインテーブルは勤怠ファイル。
 *              : 社員マスタと年月日をINNER JOIN。
 *              : ★注意事項★
 *              : このViewは原則[VB_勤怠データDL_勤怠]の派生でのみ改修すること。
 *              : 更新履歴の記録も合わせること。
 *              : TBP211/DataDownloader.vbにてView名をべた書きしている箇所が存在するため、View名変更時はあわせて変更すること。
 *              : 
 *  更新履歴    : Rev 18.11.19 No.17_088 勤怠大改修PJ_2次（s-682） 新規作成 by 吉村
 *              : Rev 19.2.15  No.17_088 勤怠大改修PJ_2次（s-682） by 吉村み
 *              : Rev 19.10.17 No.19_030 勤怠データダウンロードレスポンス対応の件(s-1000) by 力久
 *              : Rev 20.11.10 No.108 勤怠データダウンロードのパターン項目追加（s-1035） by 松尾
 *              : Rev 21.10.26 No.243 勤怠シフトアプリの開発（s-1038） by 鈴木
 *              : Rev 22.2.27  【保守対応】No.346 勤怠実績_勤怠に「勤務区分10回数」～を追加(help-7531) by tamura 
 *              : Rev 23.2.9 V2A9-441 勤怠データダウンロードの勤怠実績パターンに応援人件費追加対応 by 西野
 *              : Rev 24.2.21 V2A9-496 応援データを考慮した勤怠承認機能の改修（s-1227） by 川上
 *              : Rev 24.9.24  V2A9-866 「勤怠データダウンロード.勤怠実績なし」の仕様変更（s-1267） by 川上
 ************************************************************************/


    CREATE VIEW VB_勤怠データDL_勤怠_入力店舗
    
    AS
    
    SELECT
         [W_DL_B_社員年月日F].[作成日時]
        ,[W_DL_B_社員年月日F].[AspitID]
        ,[M_企業].[企業CD]
        ,[M_企業].[企業名称]
        ,[W_DL_B_社員年月日F].[表示用社員CD] AS 社員CD
        ,ISNULL([W_DL_B_社員年月日F].[氏名], '') AS 氏名
        ,[W_DL_B_社員年月日F].[社員区分] AS 社員区分
        ,CASE [W_DL_B_社員年月日F].[社員区分] WHEN 0 THEN '社員' WHEN 1 THEN 'パート' WHEN 2 THEN 'アルバイト' ELSE '' END AS 社員区分名
        ,ISNULL([W_DL_B_社員年月日F].[入社年月日], '') AS 入社年月日
        ,ISNULL([W_DL_B_社員年月日F].[退社年月日], '') AS 退社年月日
        ,[W_DL_B_社員年月日F].[年月日]
        ,((DATEPART(w, CAST([W_DL_B_社員年月日F].[年月日] AS DATETIME)) - 1) % 7) AS 曜日区分
        ,LEFT(DATENAME(w, CAST([W_DL_B_社員年月日F].[年月日] AS DATETIME)), 1) AS 曜日
        ,CASE WHEN [W_DL_B_社員年月日F].[休日区分] = 3 THEN 1 ELSE 0 END AS 祝日区分
        ,ISNULL([W_DL_B_勤怠実績F].[店舗CD], ISNULL([月度別社員履歴].[店舗CD],[所属店舗].[店舗CD])) AS 店舗CD
        ,ISNULL([M_店舗].[店舗名称], ISNULL([社員履歴店舗].[店舗名称],[所属店舗].[店舗名称])) AS 店舗名称
        ,ISNULL([W_DL_B_勤怠実績F].[部署CD], ISNULL([月度別社員履歴].[部署CD],[所属部署].[部署CD])) AS 部署CD
        ,ISNULL([M_部署].[部署名称], ISNULL([社員履歴部署].[部署名称],[所属部署].[部署名称])) AS 部署名称
        ,ISNULL([W_DL_B_勤怠実績F].[適用区分], 0) AS 適用区分
        ,ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) AS 勤務区分
        ,ISNULL(勤務区分_企業別.[名称], ISNULL(勤務区分_企業固定.[名称], ISNULL(勤務区分_共通.[名称], ''))) AS 勤務区分名称
        ,ISNULL(勤務区分_企業別.[種別], ISNULL(勤務区分_企業固定.[種別], ISNULL(勤務区分_共通.[種別], 1))) AS 勤務種別
        ,ISNULL([W_DL_B_勤怠実績F].[打刻出勤時間], '') AS 打刻出勤時間
        ,ISNULL([W_DL_B_勤怠実績F].[打刻退勤時間], '') AS 打刻退勤時間
        ,ISNULL([W_DL_B_勤怠実績F].[打刻休憩1開始時間], '') AS 打刻休憩1開始時間
        ,ISNULL([W_DL_B_勤怠実績F].[打刻休憩1終了時間], '') AS 打刻休憩1終了時間
        ,ISNULL([W_DL_B_勤怠実績F].[打刻休憩2開始時間], '') AS 打刻休憩2開始時間
        ,ISNULL([W_DL_B_勤怠実績F].[打刻休憩2終了時間], '') AS 打刻休憩2終了時間
        ,ISNULL([W_DL_B_勤怠実績F].[打刻休憩3開始時間], '') AS 打刻休憩3開始時間
        ,ISNULL([W_DL_B_勤怠実績F].[打刻休憩3終了時間], '') AS 打刻休憩3終了時間
        ,ISNULL([W_DL_B_勤怠実績F].[出勤時間], '') AS 出勤時間
        ,ISNULL([W_DL_B_勤怠実績F].[退勤時間], '') AS 退勤時間
        ,ISNULL([W_DL_B_勤怠実績F].[休憩1開始時間], '') AS 休憩1開始時間
        ,ISNULL([W_DL_B_勤怠実績F].[休憩1終了時間], '') AS 休憩1終了時間
        ,ISNULL([W_DL_B_勤怠実績F].[休憩2開始時間], '') AS 休憩2開始時間
        ,ISNULL([W_DL_B_勤怠実績F].[休憩2終了時間], '') AS 休憩2終了時間
        ,ISNULL([W_DL_B_勤怠実績F].[休憩3開始時間], '') AS 休憩3開始時間
        ,ISNULL([W_DL_B_勤怠実績F].[休憩3終了時間], '') AS 休憩3終了時間
        ,ISNULL([W_DL_B_勤怠実績F].[実労働時間], 0) AS 実労働時間
        ,ISNULL([W_DL_B_勤怠実績F].[単価1時間], 0) AS 単価1時間
        ,ISNULL([W_DL_B_勤怠実績F].[単価2時間], 0) AS 単価2時間
        ,ISNULL([W_DL_B_勤怠実績F].[単価3時間], 0) AS 単価3時間
        ,ISNULL([W_DL_B_勤怠実績F].[単価4時間], 0) AS 単価4時間
        ,ISNULL([W_DL_B_勤怠実績F].[休憩1時間], 0) AS 休憩1時間
        ,ISNULL([W_DL_B_勤怠実績F].[休憩2時間], 0) AS 休憩2時間
        ,ISNULL([W_DL_B_勤怠実績F].[休憩3時間], 0) AS 休憩3時間
        ,ISNULL([W_DL_B_勤怠実績F].[残業時間], 0) AS 残業時間
        ,ISNULL([W_DL_B_勤怠実績F].[単価1残業時間], 0) AS 単価1残業時間
        ,ISNULL([W_DL_B_勤怠実績F].[単価2残業時間], 0) AS 単価2残業時間
        ,ISNULL([W_DL_B_勤怠実績F].[単価3残業時間], 0) AS 単価3残業時間
        ,ISNULL([W_DL_B_勤怠実績F].[単価4残業時間], 0) AS 単価4残業時間
        ,ISNULL([W_DL_B_勤怠実績F].[普通残業時間], 0) AS 普通残業時間
        ,ISNULL([W_DL_B_勤怠実績F].[深夜時間], 0) AS 深夜時間
        ,ISNULL([W_DL_B_勤怠実績F].[深夜残業時間], 0) AS 深夜残業時間
        ,ISNULL(CASE WHEN ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) = 1 THEN [W_DL_B_勤怠実績F].[深夜残業時間] ELSE 0 END, 0) AS 休出深夜残業時間
        ,ISNULL(CASE WHEN ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) = 1 THEN [W_DL_B_勤怠実績F].[残業時間] ELSE 0 END, 0) AS 休出残業時間
        ,ISNULL([W_DL_B_勤怠実績F].[早出時間], 0) AS 早出時間
        ,ISNULL([W_DL_B_勤怠実績F].[遅刻早退時間], 0) AS 遅刻早退時間
        ,ISNULL([W_DL_B_勤怠実績F].[所定内残業時間], 0) AS 所定内残業時間
        ,ISNULL([W_DL_B_勤怠実績F].[人件費], 0) AS 人件費
        ,ISNULL([W_DL_B_勤怠実績F].[調整金額1], 0) AS 調整金額1
        ,ISNULL([W_DL_B_勤怠実績F].[調整金額2], 0) AS 調整金額2
        ,ISNULL([W_DL_B_勤怠実績F].[調整金額3], 0) AS 調整金額3
        ,ISNULL([W_DL_B_勤怠実績F].[交通費], 0) AS 交通費
        ,ISNULL([W_DL_B_勤怠実績F].[人件費], 0) + ISNULL([W_DL_B_勤怠実績F].[交通費], 0) AS 支給総額
        ,ISNULL([W_DL_B_勤怠実績F].[ｶｳﾝﾄ1], 0) AS ｶｳﾝﾄ1
        ,ISNULL([W_DL_B_勤怠実績F].[ｶｳﾝﾄ2], 0) AS ｶｳﾝﾄ2
        ,ISNULL([W_DL_B_勤怠実績F].[ｶｳﾝﾄ3], 0) AS ｶｳﾝﾄ3
        ,ISNULL([W_DL_B_勤怠実績F].[ｶｳﾝﾄ4], 0) AS ｶｳﾝﾄ4
        ,ISNULL([W_DL_B_勤怠実績F].[ｶｳﾝﾄ5], 0) AS ｶｳﾝﾄ5
        ,ISNULL([W_DL_B_勤怠実績F].[ｶｳﾝﾄ金額1], 0) AS ｶｳﾝﾄ金額1
        ,ISNULL([W_DL_B_勤怠実績F].[ｶｳﾝﾄ金額2], 0) AS ｶｳﾝﾄ金額2
        ,ISNULL([W_DL_B_勤怠実績F].[ｶｳﾝﾄ金額3], 0) AS ｶｳﾝﾄ金額3
        ,ISNULL([W_DL_B_勤怠実績F].[ｶｳﾝﾄ金額4], 0) AS ｶｳﾝﾄ金額4
        ,ISNULL([W_DL_B_勤怠実績F].[ｶｳﾝﾄ金額5], 0) AS ｶｳﾝﾄ金額5
        ,ISNULL([W_DL_B_勤怠実績F].[ｶｳﾝﾄ金額1], 0) +
         ISNULL([W_DL_B_勤怠実績F].[ｶｳﾝﾄ金額2], 0) +
         ISNULL([W_DL_B_勤怠実績F].[ｶｳﾝﾄ金額3], 0) +
         ISNULL([W_DL_B_勤怠実績F].[ｶｳﾝﾄ金額4], 0) +
         ISNULL([W_DL_B_勤怠実績F].[ｶｳﾝﾄ金額5], 0) AS ｶｳﾝﾄ金額合計
        ,ISNULL([W_DL_B_勤怠実績F].[入力店舗CD], 0) AS 入力店舗CD
        ,ISNULL([W_DL_B_勤怠実績F].[応援ﾌﾗｸﾞ], 0) AS 応援ﾌﾗｸﾞ
        ,ISNULL([W_DL_B_勤怠実績F].[修正ﾌﾗｸﾞ], 0) AS 修正ﾌﾗｸﾞ
        ,ISNULL([W_DL_B_勤怠実績F].[打刻なしﾌﾗｸﾞ], 0) AS 打刻なしﾌﾗｸﾞ
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 0 THEN 1 ELSE 0 END AS 通常回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 1 THEN 1 ELSE 0 END AS 休出回数
        ,CASE WHEN ISNULL(勤務区分_企業別.[種別], ISNULL(勤務区分_企業固定.[種別], ISNULL(勤務区分_共通.[種別], 0))) = 0 THEN 1 ELSE 0 END AS 出勤回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 2 THEN 1 ELSE 0 END AS 公休回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 3 THEN 1 ELSE 0 END AS 有休回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 4 THEN 1 ELSE 0 END AS 代休回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 5 THEN 1 ELSE 0 END AS 欠勤回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 6 THEN 1 ELSE 0 END AS 忌引回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 7 THEN 1 ELSE 0 END AS 勤務区分7回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 8 THEN 1 ELSE 0 END AS 勤務区分8回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 9 THEN 1 ELSE 0 END AS 勤務区分9回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 10 THEN 1 ELSE 0 END AS 勤務区分10回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 11 THEN 1 ELSE 0 END AS 勤務区分11回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 12 THEN 1 ELSE 0 END AS 勤務区分12回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 13 THEN 1 ELSE 0 END AS 勤務区分13回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 14 THEN 1 ELSE 0 END AS 勤務区分14回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 15 THEN 1 ELSE 0 END AS 勤務区分15回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 16 THEN 1 ELSE 0 END AS 勤務区分16回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 17 THEN 1 ELSE 0 END AS 勤務区分17回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 18 THEN 1 ELSE 0 END AS 勤務区分18回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 19 THEN 1 ELSE 0 END AS 勤務区分19回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 20 THEN 1 ELSE 0 END AS 勤務区分20回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 21 THEN 1 ELSE 0 END AS 勤務区分21回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 22 THEN 1 ELSE 0 END AS 勤務区分22回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 23 THEN 1 ELSE 0 END AS 勤務区分23回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 24 THEN 1 ELSE 0 END AS 勤務区分24回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 25 THEN 1 ELSE 0 END AS 勤務区分25回数
        ,CASE ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2) WHEN 26 THEN 1 ELSE 0 END AS 勤務区分26回数
        ,ISNULL(応援集計.応援回数, 0) AS 応援回数
        ,ISNULL(応援集計.応援実労働時間, 0) AS 応援実労働時間
        ,ISNULL(応援集計.応援単価1時間, 0) AS 応援単価1時間
        ,ISNULL(応援集計.応援単価2時間, 0) AS 応援単価2時間
        ,ISNULL(応援集計.応援単価3時間, 0) AS 応援単価3時間
        ,ISNULL(応援集計.応援単価4時間, 0) AS 応援単価4時間
        ,ISNULL(応援集計.ｶｳﾝﾄ1応援, 0)     AS ｶｳﾝﾄ1応援
        ,ISNULL(応援集計.ｶｳﾝﾄ2応援, 0)     AS ｶｳﾝﾄ2応援
        ,ISNULL(応援集計.ｶｳﾝﾄ3応援, 0)     AS ｶｳﾝﾄ3応援
        ,ISNULL(応援集計.ｶｳﾝﾄ4応援, 0)     AS ｶｳﾝﾄ4応援
        ,ISNULL(応援集計.ｶｳﾝﾄ5応援, 0)     AS ｶｳﾝﾄ5応援
        ,ISNULL(応援集計.ｶｳﾝﾄ金額1応援, 0) AS ｶｳﾝﾄ金額1応援
        ,ISNULL(応援集計.ｶｳﾝﾄ金額2応援, 0) AS ｶｳﾝﾄ金額2応援
        ,ISNULL(応援集計.ｶｳﾝﾄ金額3応援, 0) AS ｶｳﾝﾄ金額3応援
        ,ISNULL(応援集計.ｶｳﾝﾄ金額4応援, 0) AS ｶｳﾝﾄ金額4応援
        ,ISNULL(応援集計.ｶｳﾝﾄ金額5応援, 0) AS ｶｳﾝﾄ金額5応援
        ,ISNULL(応援集計.応援残業時間, 0) AS 応援残業時間
        ,CASE WHEN [W_DL_B_勤怠実績F].[年月日] >= [W_DL_B_社員年月日F].[新単価開始日] THEN [W_DL_B_社員年月日F].[新基本単価] ELSE [W_DL_B_社員年月日F].[基本単価] END AS 基本単価
        ,CASE WHEN [W_DL_B_勤怠実績F].[年月日] >= [W_DL_B_社員年月日F].[新単価開始日] THEN [W_DL_B_社員年月日F].[新日給] ELSE [W_DL_B_社員年月日F].[日給] END AS 日給
        ,CASE WHEN [W_DL_B_勤怠実績F].[年月日] >= [W_DL_B_社員年月日F].[新単価開始日] THEN [W_DL_B_社員年月日F].[新月給] ELSE [W_DL_B_社員年月日F].[月給] END AS 月給
        ,CASE [W_DL_B_社員年月日F].[給与区分]
         WHEN 0 THEN CASE WHEN [W_DL_B_勤怠実績F].[年月日] >= [W_DL_B_社員年月日F].[新単価開始日] THEN [W_DL_B_社員年月日F].[新月給] ELSE [W_DL_B_社員年月日F].[月給] END
         WHEN 1 THEN CASE WHEN [W_DL_B_勤怠実績F].[年月日] >= [W_DL_B_社員年月日F].[新単価開始日] THEN [W_DL_B_社員年月日F].[新日給] ELSE [W_DL_B_社員年月日F].[日給] END
         WHEN 2 THEN CASE WHEN [W_DL_B_勤怠実績F].[年月日] >= [W_DL_B_社員年月日F].[新単価開始日] THEN [W_DL_B_社員年月日F].[新基本単価] ELSE [W_DL_B_社員年月日F].[基本単価] END
         ELSE NULL
         END AS 給与額
        ,ISNULL([W_DL_B_勤怠実績F].[時間帯1単価] * ([W_DL_B_勤怠実績F].[単価1時間] - ISNULL(応援単価1時間,0)) + ISNULL(単価1金額応援,0), 0) AS 単価1金額
        ,ISNULL([W_DL_B_勤怠実績F].[時間帯2単価] * ([W_DL_B_勤怠実績F].[単価2時間] - ISNULL(応援単価2時間,0)) + ISNULL(単価2金額応援,0), 0) AS 単価2金額
        ,ISNULL([W_DL_B_勤怠実績F].[時間帯3単価] * ([W_DL_B_勤怠実績F].[単価3時間] - ISNULL(応援単価3時間,0)) + ISNULL(単価3金額応援,0), 0) AS 単価3金額
        ,ISNULL([W_DL_B_勤怠実績F].[時間帯4単価] * ([W_DL_B_勤怠実績F].[単価4時間] - ISNULL(応援単価4時間,0)) + ISNULL(単価4金額応援,0), 0) AS 単価4金額
        ,ISNULL([W_DL_B_勤怠実績F].[備考], '') AS 備考
        ,ISNULL([W_DL_B_勤怠実績F].[更新日付], '') AS 更新日付
        ,ISNULL(所属店舗.[店舗CD], 0) AS 所属店舗CD
        ,ISNULL(所属店舗.[店舗名称], '') AS 所属店舗名称
        ,ISNULL(所属店舗.[地区CD], 0) AS 地区CD
        ,ISNULL([M_地区].[地区名称], '') AS 地区名称
        ,ISNULL(所属店舗.[業態CD], 0) AS 業態CD
        ,ISNULL([M_業態].[業態名称], '') AS 業態名称
        ,ISNULL(所属部署.[部署CD], 0) AS 所属部署CD
        ,ISNULL(所属部署.[部署名称], '') AS 所属部署名称
        ,[W_DL_B_社員年月日F].[給与区分]
        ,CASE [W_DL_B_社員年月日F].[給与区分] WHEN 0 THEN '月給' WHEN 1 THEN '日給' WHEN 2 THEN '時給' ELSE '' END AS 給与区分名
        ,ISNULL([W_DL_B_社員年月日F].[管理区分], 0) AS 管理区分
        ,ISNULL(管理区分1.[管理区分名称], '') AS 管理区分1名称
        ,ISNULL([W_DL_B_社員年月日F].[管理区分2], 0) AS 管理区分2
        ,ISNULL(管理区分2.[管理区分名称], '') AS 管理区分2名称
        ,ISNULL([W_DL_B_社員年月日F].[管理区分3], 0) AS 管理区分3
        ,ISNULL(管理区分3.[管理区分名称], '') AS 管理区分3名称
        ,ISNULL([W_DL_B_社員年月日F].[備考], '') AS 社員備考
        --移行データ対応用項目
        ,0 AS 遅刻時間
        ,0 AS 早退時間
        ,0 AS 交通費ｻﾌﾞ
        ,CASE [W_DL_B_社員年月日F].[給与区分] WHEN 0 THEN ISNULL([W_DL_B_勤怠実績F].[人件費], 0) ELSE 0 END AS 月給人件費
        ,ISNULL([W_DL_B_勤怠実績F].[人件費], 0) AS 支給額
        --勤怠申請関連項目
        ,最新申請.勤怠申請日時
        ,最新申請.勤怠申請理由
        ,最新申請.勤怠承認ユーザ
        ,最新申請.勤怠承認日時
    FROM [W_DL_B_社員年月日F] WITH(NOLOCK)
   INNER JOIN [M_企業] WITH(NOLOCK)
      ON [M_企業].[企業CD] = [W_DL_B_社員年月日F].[企業CD]
    LEFT JOIN [M_店舗]
      AS 所属店舗 WITH(NOLOCK)
      ON 所属店舗.[企業CD] = [W_DL_B_社員年月日F].[企業CD]
     AND 所属店舗.[店舗CD] = CASE WHEN [W_DL_B_社員年月日F].[年月日] >= [W_DL_B_社員年月日F].[新店舗開始日] THEN [W_DL_B_社員年月日F].[新店舗CD] ELSE [W_DL_B_社員年月日F].[店舗CD] END
    LEFT JOIN [M_部署]
      AS 所属部署 WITH(NOLOCK)
      ON 所属部署.[企業CD] = [W_DL_B_社員年月日F].[企業CD]
     AND 所属部署.[部署CD] = CASE WHEN [W_DL_B_社員年月日F].[年月日] >= [W_DL_B_社員年月日F].[新店舗開始日] THEN [W_DL_B_社員年月日F].[新部署CD] ELSE [W_DL_B_社員年月日F].[部署CD] END
    LEFT JOIN [M_地区] WITH(NOLOCK)
      ON [M_地区].[企業CD] = 所属店舗.[企業CD]
     AND [M_地区].[地区CD] = 所属店舗.[地区CD]
    LEFT JOIN [M_業態] WITH(NOLOCK)
      ON [M_業態].[企業CD] = 所属店舗.[企業CD]
     AND [M_業態].[業態CD] = 所属店舗.[業態CD]
    LEFT JOIN [M_管理区分]
      AS 管理区分1 WITH(NOLOCK)
      ON 管理区分1.[企業CD]     = [W_DL_B_社員年月日F].[企業CD]
     AND 管理区分1.[管理区分CD] = [W_DL_B_社員年月日F].[管理区分]
    LEFT JOIN [M_管理区分]
      AS 管理区分2 WITH(NOLOCK)
      ON 管理区分2.[企業CD]     = [W_DL_B_社員年月日F].[企業CD]
     AND 管理区分2.[管理区分CD] = [W_DL_B_社員年月日F].[管理区分2]
    LEFT JOIN [M_管理区分]
      AS 管理区分3 WITH(NOLOCK)
      ON 管理区分3.[企業CD]     = [W_DL_B_社員年月日F].[企業CD]
     AND 管理区分3.[管理区分CD] = [W_DL_B_社員年月日F].[管理区分3]
   -- W_DL_B_勤怠実績F関連テーブル
    LEFT JOIN [W_DL_B_勤怠実績F] WITH(NOLOCK)
      ON [W_DL_B_勤怠実績F].[作成日時]   = [W_DL_B_社員年月日F].[作成日時]
     AND [W_DL_B_勤怠実績F].[AspitID] = [W_DL_B_社員年月日F].[AspitID]
     AND [W_DL_B_勤怠実績F].[企業CD] = [W_DL_B_社員年月日F].[企業CD]
     AND [W_DL_B_勤怠実績F].[社員CD] = [W_DL_B_社員年月日F].[社員CD]
     AND [W_DL_B_勤怠実績F].[年月日] = [W_DL_B_社員年月日F].[年月日]
    LEFT JOIN [M_店舗] WITH(NOLOCK)
      ON [M_店舗].[企業CD] = [W_DL_B_勤怠実績F].[企業CD]
     AND [M_店舗].[店舗CD] = [W_DL_B_勤怠実績F].[店舗CD]
    LEFT JOIN [M_部署] WITH(NOLOCK)
      ON [M_部署].[企業CD] = [W_DL_B_勤怠実績F].[企業CD]
     AND [M_部署].[部署CD] = [W_DL_B_勤怠実績F].[部署CD]
    LEFT JOIN [M_企業修正]
      AS FC判定用企業修正 WITH(NOLOCK)
      ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]
     AND FC判定用企業修正.FC店舗設定 = 1
    LEFT JOIN [M_勤怠基本勤務区分設定]
      AS 勤務区分_企業別 WITH(NOLOCK)
      ON 勤務区分_企業別.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [W_DL_B_勤怠実績F].[企業CD])
     AND 勤務区分_企業別.[区分] = [W_DL_B_勤怠実績F].[勤務区分]
     AND 勤務区分_企業別.[区分] >= 7
    LEFT JOIN [M_勤怠基本勤務区分設定_企業固定]
      AS 勤務区分_企業固定 WITH(NOLOCK)
      ON 勤務区分_企業固定.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [W_DL_B_勤怠実績F].[企業CD])
     AND 勤務区分_企業固定.[区分] = [W_DL_B_勤怠実績F].[勤務区分]
     AND 勤務区分_企業固定.[区分] <= 6
    LEFT JOIN [M_勤怠基本勤務区分設定]
      AS 勤務区分_共通 WITH(NOLOCK)
      ON 勤務区分_共通.[企業CD] = 0
     AND 勤務区分_共通.[区分] = ISNULL([W_DL_B_勤怠実績F].[勤務区分], 2)
    LEFT JOIN
       (SELECT
             [作成日時]
            ,[AspitID]
            ,[企業CD]
            ,[社員CD]
            ,[年月日]
            ,COUNT(*) AS 応援回数
            ,SUM([実労働時間]) AS 応援実労働時間
            ,SUM([単価1時間]) AS 応援単価1時間
            ,SUM([単価2時間]) AS 応援単価2時間
            ,SUM([単価3時間]) AS 応援単価3時間
            ,SUM([単価4時間]) AS 応援単価4時間
            ,SUM([ｶｳﾝﾄ1]) AS ｶｳﾝﾄ1応援
            ,SUM([ｶｳﾝﾄ2]) AS ｶｳﾝﾄ2応援
            ,SUM([ｶｳﾝﾄ3]) AS ｶｳﾝﾄ3応援
            ,SUM([ｶｳﾝﾄ4]) AS ｶｳﾝﾄ4応援
            ,SUM([ｶｳﾝﾄ5]) AS ｶｳﾝﾄ5応援
            ,SUM([ｶｳﾝﾄ金額1]) AS ｶｳﾝﾄ金額1応援
            ,SUM([ｶｳﾝﾄ金額2]) AS ｶｳﾝﾄ金額2応援
            ,SUM([ｶｳﾝﾄ金額3]) AS ｶｳﾝﾄ金額3応援
            ,SUM([ｶｳﾝﾄ金額4]) AS ｶｳﾝﾄ金額4応援
            ,SUM([ｶｳﾝﾄ金額5]) AS ｶｳﾝﾄ金額5応援
            ,SUM([残業時間]) AS 応援残業時間
            ,SUM([単価1時間]*[時間帯1単価]) AS 単価1金額応援
            ,SUM([単価2時間]*[時間帯2単価]) AS 単価2金額応援
            ,SUM([単価3時間]*[時間帯3単価]) AS 単価3金額応援
            ,SUM([単価4時間]*[時間帯4単価]) AS 単価4金額応援
        FROM [W_DL_B_応援実績F] WITH(NOLOCK)
        GROUP BY
             [作成日時] 
            ,[AspitID]
            ,[企業CD]
            ,[社員CD]
            ,[年月日]
       ) 応援集計
      ON 応援集計.[作成日時] = [W_DL_B_勤怠実績F].[作成日時]
     AND 応援集計.[AspitID] = [W_DL_B_勤怠実績F].[AspitID]
     AND 応援集計.[企業CD] = [W_DL_B_勤怠実績F].[企業CD]
     AND 応援集計.[社員CD] = [W_DL_B_勤怠実績F].[社員CD]
     AND 応援集計.[年月日] = [W_DL_B_勤怠実績F].[年月日]
   -- 最新の申請情報を取得
  LEFT JOIN
       (SELECT 企業CD
             , 社員CD
             , 年月日
             , 申請日時 AS 勤怠申請日時
             , 申請理由 AS 勤怠申請理由
             , 承認却下日時 AS 勤怠承認日時
             , 承認却下ユーザID AS 勤怠承認ユーザ
          FROM B_勤怠実績申請F AS SUB WITH(NOLOCK)
         WHERE SUB.承認ステータス = 1
           AND NOT EXISTS
               (SELECT *
                  FROM B_勤怠実績申請F AS TEMP WITH(NOLOCK)
                 WHERE TEMP.企業CD = SUB.企業CD
                   AND TEMP.年月日 = SUB.年月日
                   AND TEMP.社員CD = SUB.社員CD
                   AND TEMP.承認ステータス = 1
                   AND TEMP.承認却下日時 > SUB.承認却下日時
               )
       ) 最新申請
      ON 最新申請.[企業CD] = [W_DL_B_勤怠実績F].[企業CD]
     AND 最新申請.[社員CD] = [W_DL_B_勤怠実績F].[社員CD]
     AND 最新申請.[年月日] = [W_DL_B_勤怠実績F].[年月日]
    LEFT JOIN [M_勤怠基本] WITH(NOLOCK)
      ON [M_勤怠基本].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [W_DL_B_社員年月日F].[企業CD])
    LEFT JOIN [W_DL_M_月度別社員履歴]
      AS 月度別社員履歴 WITH(NOLOCK)
      ON 月度別社員履歴.[作成日時] = [W_DL_B_社員年月日F].[作成日時]
     AND 月度別社員履歴.[AspitID] = [W_DL_B_社員年月日F].[AspitID]
     AND 月度別社員履歴.[締年月度] = CASE WHEN [W_DL_B_社員年月日F].[社員区分] = 0
                                     THEN dbo.fn_GetGetsudo([W_DL_B_社員年月日F].[年月日], M_勤怠基本.締日, M_勤怠基本.月度ﾌﾗｸﾞ) 
                                     ELSE dbo.fn_GetGetsudo([W_DL_B_社員年月日F].[年月日], M_勤怠基本.締日PA, M_勤怠基本.月度ﾌﾗｸﾞPA) 
　　　　　　　　　　　　　　　　　　 END
     AND 月度別社員履歴.[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [W_DL_B_社員年月日F].[企業CD])
     AND 月度別社員履歴.[社員CD] = [W_DL_B_社員年月日F].[社員CD]
    LEFT JOIN 
       (SELECT 企業CD
             , 店舗CD
             , 店舗名称
          FROM M_店舗  WITH(NOLOCK)
          ) 社員履歴店舗 
      ON [社員履歴店舗].[企業CD] = [月度別社員履歴].[企業CD]
     AND [社員履歴店舗].[店舗CD] = [月度別社員履歴].[店舗CD]
    LEFT JOIN 
       (SELECT 企業CD
             , 部署CD
             , 部署名称
          FROM M_部署  WITH(NOLOCK)
          ) 社員履歴部署
      ON [社員履歴部署].[企業CD] = [月度別社員履歴].[企業CD]
     AND [社員履歴部署].[部署CD] = [月度別社員履歴].[部署CD]



GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

