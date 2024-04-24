if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_勤怠データDL_勤怠集計_年月]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VB_勤怠データDL_勤怠集計_年月]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VB_勤怠データDL_勤怠集計_年月]
 *  備考        : VTB_給与連携DL_勤怠集計_年月の勤怠DB版
 *              : 以下の項目はVTB_給与連携DL_勤怠集計_年月の互換用
 *              : ・遅刻時間（元々０固定）
 *              : ・早退時間（元々０固定）
 *              : [VB_勤怠データDL_勤怠集計]に類似。差は以下の通り。
 *              : ・[W_DL_B_勤怠実績締集計F].[適用区分] 無し
 *              : ・[W_DL_B_勤怠実績締集計F].[基本単価]～[ﾏｽﾀ新単価4] 無し
 *              : ・[W_DL_B_勤怠実績締集計F].[更新日付] 無し
 *              : ・[W_DL_B_勤怠実績締集計F].[区分0件数]などの数量系項目はSUM()
 *              : ・「月変形超過時間」が追加
 *              : ・「60時間超残業」が追加
 *              : ・「人件費累計」は単純なSUM()ではない
 *              : 
 *  更新履歴    : Rev 18.11.19 No.17_088 勤怠大改修PJ_2次（s-682） 新規作成 by 吉村
 *              : Rev 19.6.6 「ｶｳﾝﾄ金額応援合計」追加 by 高木
 *              : Rev 20.11.10 No.108 勤怠データダウンロードのパターン項目追加（s-1035） by 松尾
 *              : Rev 24.4.10 V2A9-477 勤怠データダウンロードにて[マスタ基本単価_当月度開始時点]項目を追加する件（s-1217） by 川上
 ************************************************************************/


    CREATE VIEW VB_勤怠データDL_勤怠集計_年月
    
    AS
    
    SELECT
         [W_DL_B_勤怠実績締集計F].[作成日時]
        ,[W_DL_B_勤怠実績締集計F].[AspitID]
        ,[W_DL_B_勤怠実績締集計F].[企業CD]
        ,[M_企業].[企業名称]
        ,LEFT([W_DL_B_勤怠実績締集計F].[年月],4) + RIGHT([W_DL_B_勤怠実績締集計F].[年月],2) AS 年月YYYYMM
        ,[W_DL_B_勤怠実績締集計F].[年月]
        ,[M_社員].[表示用社員CD] AS 社員CD
        ,[M_社員].[社員区分] AS 社員区分
        ,CASE [M_社員].[社員区分] WHEN 0 THEN '社員' WHEN 1 THEN 'パート' WHEN 2 THEN 'アルバイト' ELSE '' END AS 社員区分名
        ,ISNULL([M_社員].[氏名], '') AS 氏名
        ,ISNULL([M_社員].[入社年月日], '') AS 入社年月日
        ,ISNULL([M_社員].[退社年月日], '') AS 退社年月日
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分0件数], 0)) AS 通常回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分0時間], 0)) AS 通常時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分1件数], 0)) AS 休出回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分1時間], 0)) AS 休出時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分2件数], 0)) AS 公休回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分2時間], 0)) AS 公休時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分3件数], 0)) AS 有休回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分3時間], 0)) AS 有休時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分4件数], 0)) AS 代休回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分4時間], 0)) AS 代休時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分5件数], 0)) AS 欠勤回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分5時間], 0)) AS 欠勤時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分6件数], 0)) AS 忌引回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分6時間], 0)) AS 忌引時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分7件数], 0)) AS 勤務区分7回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分7時間], 0)) AS 勤務区分7時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分8件数], 0)) AS 勤務区分8回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分8時間], 0)) AS 勤務区分8時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分9件数], 0)) AS 勤務区分9回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分9時間], 0)) AS 勤務区分9時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分10件数], 0)) AS 勤務区分10回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分10時間], 0)) AS 勤務区分10時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分11件数], 0)) AS 勤務区分11回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分11時間], 0)) AS 勤務区分11時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分12件数], 0)) AS 勤務区分12回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分12時間], 0)) AS 勤務区分12時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分13件数], 0)) AS 勤務区分13回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分13時間], 0)) AS 勤務区分13時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分14件数], 0)) AS 勤務区分14回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分14時間], 0)) AS 勤務区分14時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分15件数], 0)) AS 勤務区分15回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分15時間], 0)) AS 勤務区分15時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分16件数], 0)) AS 勤務区分16回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分16時間], 0)) AS 勤務区分16時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分17件数], 0)) AS 勤務区分17回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分17時間], 0)) AS 勤務区分17時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分18件数], 0)) AS 勤務区分18回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分18時間], 0)) AS 勤務区分18時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分19件数], 0)) AS 勤務区分19回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分19時間], 0)) AS 勤務区分19時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分20件数], 0)) AS 勤務区分20回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分20時間], 0)) AS 勤務区分20時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分21件数], 0)) AS 勤務区分21回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分21時間], 0)) AS 勤務区分21時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分22件数], 0)) AS 勤務区分22回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分22時間], 0)) AS 勤務区分22時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分23件数], 0)) AS 勤務区分23回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分23時間], 0)) AS 勤務区分23時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分24件数], 0)) AS 勤務区分24回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分24時間], 0)) AS 勤務区分24時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分25件数], 0)) AS 勤務区分25回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分25時間], 0)) AS 勤務区分25時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分26件数], 0)) AS 勤務区分26回数
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[区分26時間], 0)) AS 勤務区分26時間
        ,SUM(CASE WHEN 店舗別勤務区分設定.[区分00_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分0件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分01_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分1件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分02_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分2件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分03_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分3件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分04_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分4件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分05_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分5件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分06_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分6件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分07_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分7件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分08_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分8件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分09_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分9件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分10_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分10件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分11_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分11件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分12_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分12件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分13_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分13件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分14_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分14件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分15_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分15件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分16_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分16件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分17_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分17件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分18_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分18件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分19_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分19件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分20_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分20件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分21_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分21件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分22_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分22件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分23_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分23件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分24_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分24件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分25_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分25件数], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分26_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分26件数], 0) ELSE 0 END) AS 出勤回数
        ,SUM(CASE WHEN 店舗別勤務区分設定.[区分00_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分0時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分01_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分1時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分02_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分2時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分03_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分3時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分04_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分4時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分05_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分5時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分06_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分6時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分07_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分7時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分08_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分8時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分09_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分9時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分10_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分10時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分11_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分11時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分12_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分12時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分13_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分13時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分14_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分14時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分15_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分15時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分16_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分16時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分17_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分17時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分18_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分18時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分19_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分19時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分20_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分20時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分21_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分21時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分22_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分22時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分23_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分23時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分24_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分24時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分25_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分25時間], 0) ELSE 0 END +
             CASE WHEN 店舗別勤務区分設定.[区分26_種別] = 0 THEN ISNULL([W_DL_B_勤怠実績締集計F].[区分26時間], 0) ELSE 0 END) AS 出勤時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[実労働時間], 0)) AS 実労働時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[実労働時間], 0) - ISNULL([W_DL_B_勤怠実績締集計F].[残業時間], 0)) AS 通常労働時間
        ,CASE WHEN
            CASE WHEN [M_社員].[社員区分] = 0
            THEN ISNULL(店舗変形詳細.[労基限度_社員労働時間_週_月年換算], ISNULL([M_企業変形詳細].[労基限度_社員労働時間_週_月年換算], 0))
            ELSE ISNULL(店舗変形詳細.[労基限度_PA労働時間_週_月年換算], ISNULL([M_企業変形詳細].[労基限度_PA労働時間_週_月年換算], 0))
            END = 0
         THEN 0
         ELSE
            CASE WHEN [M_社員].[社員区分] = 0
            THEN
                CASE WHEN SUM(ISNULL([W_DL_B_勤怠実績締集計F].[実労働時間], 0)) >
                    ISNULL(店舗変形詳細.[労基限度_社員労働時間_週_月年換算], ISNULL([M_企業変形詳細].[労基限度_社員労働時間_週_月年換算], 0)) *
                    (CASE WHEN [M_勤怠基本].[締日] = 99
                    THEN DATEDIFF(day, [W_DL_B_勤怠実績締集計F].[年月]+'/01', DATEADD(month, 1, [W_DL_B_勤怠実績締集計F].[年月]+'/01'))
                    ELSE
                        (CASE WHEN [M_勤怠基本].[月度ﾌﾗｸﾞ] = 0
                        THEN DATEDIFF(day, [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR), DATEADD(month, 1, [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR)))
                        ELSE DATEDIFF(day, DATEADD(month, -1, [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR)), [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR))
                        END)
                    END) / 7
                THEN
                    SUM(ISNULL([W_DL_B_勤怠実績締集計F].[実労働時間], 0)) -
                    ISNULL(店舗変形詳細.[労基限度_社員労働時間_週_月年換算], ISNULL([M_企業変形詳細].[労基限度_社員労働時間_週_月年換算], 0)) *
                    (CASE WHEN [M_勤怠基本].[締日] = 99
                     THEN DATEDIFF(day, [W_DL_B_勤怠実績締集計F].[年月]+'/01', DATEADD(month, 1, [W_DL_B_勤怠実績締集計F].[年月]+'/01'))
                     ELSE
                        (CASE WHEN [M_勤怠基本].[月度ﾌﾗｸﾞ] = 0
                        THEN DATEDIFF(day, [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR), DATEADD(month, 1, [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR)))
                        ELSE DATEDIFF(day, DATEADD(month, -1, [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR)), [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日] AS VARCHAR))
                        END)
                     END) / 7
                ELSE 0
                END
            ELSE
                CASE WHEN SUM(ISNULL([W_DL_B_勤怠実績締集計F].[実労働時間], 0)) >
                    ISNULL(店舗変形詳細.[労基限度_社員労働時間_週_月年換算], ISNULL([M_企業変形詳細].[労基限度_社員労働時間_週_月年換算], 0)) *
                      (CASE WHEN [M_勤怠基本].[締日PA] = 99
                       THEN DATEDIFF(day, [W_DL_B_勤怠実績締集計F].[年月]+'/01', DATEADD(month, 1, [W_DL_B_勤怠実績締集計F].[年月]+'/01'))
                       ELSE
                       (CASE WHEN [M_勤怠基本].[月度ﾌﾗｸﾞPA] = 0
                        THEN DATEDIFF(day, [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR), DATEADD(month, 1, [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR)))
                        ELSE DATEDIFF(day, DATEADD(month, -1, [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR)), [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR))
                        END)
                       END) / 7
                THEN
                    SUM(ISNULL([W_DL_B_勤怠実績締集計F].[実労働時間], 0)) -
                    ISNULL(店舗変形詳細.[労基限度_社員労働時間_週_月年換算], ISNULL([M_企業変形詳細].[労基限度_社員労働時間_週_月年換算], 0)) *
                    (CASE WHEN [M_勤怠基本].[締日PA] = 99
                     THEN DATEDIFF(day, [W_DL_B_勤怠実績締集計F].[年月]+'/01', DATEADD(month, 1, [W_DL_B_勤怠実績締集計F].[年月]+'/01'))
                     ELSE
                       (CASE WHEN [M_勤怠基本].[月度ﾌﾗｸﾞPA] = 0
                        THEN DATEDIFF(day, [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR), DATEADD(month, 1, [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR)))
                        ELSE DATEDIFF(day, DATEADD(month, -1, [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR)), [W_DL_B_勤怠実績締集計F].[年月]+'/'+CAST([M_勤怠基本].[締日PA] AS VARCHAR))
                        END)
                     END) / 7
                ELSE 0
                END
            END
         END AS 月変形超過時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[単価1時間], 0)) AS 単価1時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[単価2時間], 0)) AS 単価2時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[単価3時間], 0)) AS 単価3時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[単価4時間], 0)) AS 単価4時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[単価1金額], 0)) AS 単価1金額
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[単価2金額], 0)) AS 単価2金額
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[単価3金額], 0)) AS 単価3金額
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[単価4金額], 0)) AS 単価4金額
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[残業金額], 0)) AS 残業金額
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[休憩1時間], 0)) AS 休憩1時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[休憩2時間], 0)) AS 休憩2時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[休憩3時間], 0)) AS 休憩3時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[残業時間], 0)) AS 残業時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[普通残業時間], 0)) AS 普通残業時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[単価1残業時間], 0)) AS 単価1残業時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[単価2残業時間], 0)) AS 単価2残業時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[単価3残業時間], 0)) AS 単価3残業時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[単価4残業時間], 0)) AS 単価4残業時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[深夜時間], 0)) AS 深夜時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[深夜残業時間], 0)) AS 深夜残業時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[休出深夜残業時間], 0)) AS 休出深夜残業時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[休出残業時間], 0)) AS 休出残業時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[早出時間], 0)) AS 早出時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[遅刻早退時間], 0)) AS 遅刻早退時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[算出労働時間], 0)) AS 算出労働時間
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[算出残業時間], 0)) AS 算出残業時間
        ,CASE
         WHEN (SUM(ISNULL([W_DL_B_勤怠実績締集計F].[残業時間], 0)) - 60) > 0
         THEN (SUM(ISNULL([W_DL_B_勤怠実績締集計F].[残業時間], 0)) - 60)
         ELSE 0
         END AS [60時間超残業]
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[人件費], 0)) AS 人件費
        ,ISNULL(勤怠実績締集計_累計.[人件費累計], 0) AS 人件費累計
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[調整金額1], 0)) AS 調整金額1
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[調整金額2], 0)) AS 調整金額2
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[調整金額3], 0)) AS 調整金額3
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ1], 0)) AS ｶｳﾝﾄ1
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ2], 0)) AS ｶｳﾝﾄ2
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ3], 0)) AS ｶｳﾝﾄ3
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ4], 0)) AS ｶｳﾝﾄ4
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ5], 0)) AS ｶｳﾝﾄ5
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[交通費], 0)) AS 交通費
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[応援元交通費], 0)) AS 応援元交通費
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[応援先交通費], 0)) AS 応援先交通費
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額1], 0)) AS ｶｳﾝﾄ金額1
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額2], 0)) AS ｶｳﾝﾄ金額2
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額3], 0)) AS ｶｳﾝﾄ金額3
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額4], 0)) AS ｶｳﾝﾄ金額4
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額5], 0)) AS ｶｳﾝﾄ金額5
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額1], 0) + 
             ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額2], 0) + 
             ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額3], 0) + 
             ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額4], 0) + 
             ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額5], 0)) AS ｶｳﾝﾄ金額合計
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ1応援], 0)) AS ｶｳﾝﾄ1応援
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ2応援], 0)) AS ｶｳﾝﾄ2応援
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ3応援], 0)) AS ｶｳﾝﾄ3応援
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ4応援], 0)) AS ｶｳﾝﾄ4応援
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ5応援], 0)) AS ｶｳﾝﾄ5応援
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額1応援], 0)) AS ｶｳﾝﾄ金額1応援
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額2応援], 0)) AS ｶｳﾝﾄ金額2応援
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額3応援], 0)) AS ｶｳﾝﾄ金額3応援
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額4応援], 0)) AS ｶｳﾝﾄ金額4応援
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額5応援], 0)) AS ｶｳﾝﾄ金額5応援
        ,SUM(ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額1応援], 0) + 
             ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額2応援], 0) + 
             ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額3応援], 0) + 
             ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額4応援], 0) + 
             ISNULL([W_DL_B_勤怠実績締集計F].[ｶｳﾝﾄ金額5応援], 0)) AS ｶｳﾝﾄ金額応援合計
        ,CASE WHEN [W_DL_B_勤怠実績締集計F].[時間外区分] = 3
              THEN CASE WHEN SUM([W_DL_B_勤怠実績締集計F].[残業時間]) >= [W_DL_B_勤怠実績締集計F].[定額残業時間]
                        THEN SUM([W_DL_B_勤怠実績締集計F].[残業時間]) - [W_DL_B_勤怠実績締集計F].[定額残業時間]
                        ELSE 0
                   END
              ELSE 0
         END AS 定額残業超過残業時間
        ,CASE WHEN [W_DL_B_勤怠実績締集計F].[変形労働種別] = 3 AND [W_DL_B_勤怠実績締集計F].[月所定時間] > 0
              THEN CASE WHEN SUM([W_DL_B_勤怠実績締集計F].[実労働時間]) >= [W_DL_B_勤怠実績締集計F].[月所定時間]
                        THEN SUM([W_DL_B_勤怠実績締集計F].[実労働時間]) - [W_DL_B_勤怠実績締集計F].[月所定時間]
                        ELSE 0
                   END
              ELSE 0
         END AS 月変形超過労働時間
        ,CASE WHEN [W_DL_B_勤怠実績締集計社員別F].[週40時間超過ﾌﾗｸﾞ] = 1
              THEN MAX(  CASE WHEN [W_DL_B_勤怠実績締集計社員別F].[第1週所定時間内労働] >= 40 THEN [W_DL_B_勤怠実績締集計社員別F].[第1週所定時間内労働] - 40 ELSE 0 END
                       + CASE WHEN [W_DL_B_勤怠実績締集計社員別F].[第2週所定時間内労働] >= 40 THEN [W_DL_B_勤怠実績締集計社員別F].[第2週所定時間内労働] - 40 ELSE 0 END
                       + CASE WHEN [W_DL_B_勤怠実績締集計社員別F].[第3週所定時間内労働] >= 40 THEN [W_DL_B_勤怠実績締集計社員別F].[第3週所定時間内労働] - 40 ELSE 0 END
                       + CASE WHEN [W_DL_B_勤怠実績締集計社員別F].[第4週所定時間内労働] >= 40 THEN [W_DL_B_勤怠実績締集計社員別F].[第4週所定時間内労働] - 40 ELSE 0 END
                       + CASE WHEN [W_DL_B_勤怠実績締集計社員別F].[第5週所定時間内労働] >= 40 THEN [W_DL_B_勤怠実績締集計社員別F].[第5週所定時間内労働] - 40 ELSE 0 END)
              ELSE 0
         END AS 週40時間超過所定内労働時間
        ,CASE WHEN [W_DL_B_勤怠実績締集計F].[月度内研修者区分] = 1
              THEN SUM([W_DL_B_勤怠実績締集計F].[研修労働時間])
              ELSE 0
         END AS 研修労働時間
        ,CASE WHEN [W_DL_B_勤怠実績締集計F].[月度内研修者区分] = 1
              THEN SUM([W_DL_B_勤怠実績締集計F].[実労働時間]) - SUM([W_DL_B_勤怠実績締集計F].[研修労働時間])
              ELSE 0
         END AS 研修後労働時間
        ,CASE [M_社員].[社員区分] WHEN 0 
         THEN CASE WHEN dbo.fn_Get月度開始日([W_DL_B_勤怠実績締集計F].[年月],[M_勤怠基本].[締日],[M_勤怠基本].[月度ﾌﾗｸﾞ]) < [W_DL_B_勤怠実績締集計F].[新単価開始日] 
                   THEN [W_DL_B_勤怠実績締集計F].[ﾏｽﾀ基本単価] 
              ELSE [W_DL_B_勤怠実績締集計F].[ﾏｽﾀ新基本単価] 
               END
         ELSE CASE WHEN dbo.fn_Get月度開始日([W_DL_B_勤怠実績締集計F].[年月],[M_勤怠基本].[締日PA],[M_勤怠基本].[月度ﾌﾗｸﾞPA]) < [W_DL_B_勤怠実績締集計F].[新単価開始日] 
                   THEN [W_DL_B_勤怠実績締集計F].[ﾏｽﾀ基本単価] 
              ELSE [W_DL_B_勤怠実績締集計F].[ﾏｽﾀ新基本単価] 
               END
         END AS ﾏｽﾀ基本単価_当月度開始時点
        ,[W_DL_B_勤怠実績締集計F].[年月] + '/01' AS 年月日
        ,ISNULL([M_社員].[店舗CD], 0) AS 店舗CD
        ,ISNULL([M_店舗].[店舗名称], '') AS 店舗名称
        ,ISNULL([M_社員].[部署CD], 0) AS 部署CD
        ,ISNULL([M_部署].[部署名称], '') AS 部署名称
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
        ,ISNULL([M_社員].[所定時間], 0) AS 所定時間
        --移行データ対応用項目
        ,0 AS 遅刻時間
        ,0 AS 早退時間
    FROM [W_DL_B_勤怠実績締集計F] WITH(NOLOCK)
    LEFT JOIN [W_DL_B_勤怠実績締集計社員別F] WITH(NOLOCK)
      ON [W_DL_B_勤怠実績締集計社員別F].[作成日時] = [W_DL_B_勤怠実績締集計F].[作成日時]
     AND [W_DL_B_勤怠実績締集計社員別F].[AspitID]  = [W_DL_B_勤怠実績締集計F].[AspitID]
     AND [W_DL_B_勤怠実績締集計社員別F].[企業CD]   = [W_DL_B_勤怠実績締集計F].[企業CD]
     AND [W_DL_B_勤怠実績締集計社員別F].[年月]     = [W_DL_B_勤怠実績締集計F].[年月]
     AND [W_DL_B_勤怠実績締集計社員別F].[社員CD]   = [W_DL_B_勤怠実績締集計F].[社員CD]
   INNER JOIN [M_企業] WITH(NOLOCK)
      ON [M_企業].[企業CD] = [W_DL_B_勤怠実績締集計F].[企業CD]
   INNER JOIN [M_社員] WITH(NOLOCK)
      ON [M_社員].[企業CD] = [W_DL_B_勤怠実績締集計F].[企業CD]
     AND [M_社員].[社員CD] = [W_DL_B_勤怠実績締集計F].[社員CD]
    LEFT JOIN [M_店舗] WITH(NOLOCK) -- 締時にM_社員の新旧移行は行われるので、M_社員.(旧)店舗CDを使用すればよい
      ON [M_店舗].[企業CD] = [M_社員].[企業CD]
     AND [M_店舗].[店舗CD] = [M_社員].[店舗CD]
    LEFT JOIN [M_部署] WITH(NOLOCK) -- 締時にM_社員の新旧移行は行われるので、M_社員.(旧)部署CDを使用すればよい
      ON [M_部署].[企業CD] = [M_社員].[企業CD]
     AND [M_部署].[部署CD] = [M_社員].[部署CD]
    LEFT JOIN [M_地区] WITH(NOLOCK)
      ON [M_地区].[企業CD] = [M_店舗].[企業CD]
     AND [M_地区].[地区CD] = [M_店舗].[地区CD]
    LEFT JOIN [M_業態] WITH(NOLOCK)
      ON [M_業態].[企業CD] = [M_店舗].[企業CD]
     AND [M_業態].[業態CD] = [M_店舗].[業態CD]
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
    LEFT JOIN [W_DL_M_店舗別勤務区分設定]
      AS 店舗別勤務区分設定 WITH(NOLOCK)
      ON 店舗別勤務区分設定.[作成日時] = [W_DL_B_勤怠実績締集計F].[作成日時]
     AND 店舗別勤務区分設定.[AspitID] = [W_DL_B_勤怠実績締集計F].[AspitID]
     AND 店舗別勤務区分設定.[企業CD] = [M_社員].[企業CD]
     AND 店舗別勤務区分設定.[店舗CD] = [M_社員].[店舗CD]
    LEFT JOIN [M_企業修正]
      AS FC判定用企業修正 WITH(NOLOCK)
      ON FC判定用企業修正.[企業CD] = [M_店舗].[FCｵｰﾅｰ企業CD]
     AND FC判定用企業修正.FC店舗設定 = 1
    LEFT JOIN [M_勤怠基本] WITH(NOLOCK)
      ON [M_勤怠基本].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [W_DL_B_勤怠実績締集計F].[企業CD])
    LEFT JOIN [M_企業変形] WITH(NOLOCK)
      ON [M_企業変形].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [W_DL_B_勤怠実績締集計F].[企業CD])
    LEFT JOIN [M_企業変形詳細] WITH(NOLOCK)
      ON [M_企業変形詳細].[企業CD] = ISNULL(FC判定用企業修正.[企業CD], [W_DL_B_勤怠実績締集計F].[企業CD])
     AND [M_企業変形詳細].[店舗CD] = 0
    LEFT JOIN [M_企業変形詳細]
      AS 店舗変形詳細 WITH(NOLOCK)
      ON 店舗変形詳細.[企業CD] = [W_DL_B_勤怠実績締集計F].[企業CD]
     AND 店舗変形詳細.[店舗CD] = [M_社員].[店舗CD]
    LEFT JOIN 
    (SELECT
         BASE_TBL.[作成日時]
        ,BASE_TBL.[AspitID]
        ,BASE_TBL.[企業CD]
        ,BASE_TBL.[年月]
        ,BASE_TBL.[社員CD]
        ,SUM(ISNULL(SUM_TBL.人件費, 0)) AS 人件費累計
     FROM (SELECT DISTINCT [作成日時], [AspitID], [企業CD],[年月],[社員CD] FROM [W_DL_B_勤怠実績締集計F] WITH(NOLOCK)) AS BASE_TBL
     LEFT JOIN
        (SELECT
               [作成日時]
              ,[AspitID]
              ,[企業CD]
              ,[年月]
              ,[社員CD]
              ,SUM([人件費]) AS 人件費
          FROM [W_DL_B_勤怠実績締集計F] WITH(NOLOCK)
         GROUP BY
               [作成日時]
			  ,[AspitID]
			  ,[企業CD]
              ,[年月]
              ,[社員CD]
        ) AS SUM_TBL
          ON SUM_TBL.作成日時 = BASE_TBL.作成日時
		 AND SUM_TBL.AspitID = BASE_TBL.AspitID
		 AND SUM_TBL.[企業CD] = BASE_TBL.[企業CD]
         AND SUM_TBL.[年月] >= LEFT(BASE_TBL.[年月], 4) + '/01'
         AND SUM_TBL.[年月] <= BASE_TBL.[年月]
         AND SUM_TBL.[社員CD] = BASE_TBL.[社員CD]
     GROUP BY
         BASE_TBL.[作成日時]
		,BASE_TBL.[AspitID]
		,BASE_TBL.[企業CD]
        ,BASE_TBL.[年月]
        ,BASE_TBL.[社員CD]
    ) AS 勤怠実績締集計_累計
    ON 勤怠実績締集計_累計.[作成日時] = [W_DL_B_勤怠実績締集計F].[作成日時]
	AND 勤怠実績締集計_累計.[AspitID] = [W_DL_B_勤怠実績締集計F].[AspitID]
	AND 勤怠実績締集計_累計.[企業CD] = [W_DL_B_勤怠実績締集計F].[企業CD]
    AND 勤怠実績締集計_累計.[年月] = [W_DL_B_勤怠実績締集計F].[年月]
    AND 勤怠実績締集計_累計.[社員CD] = [W_DL_B_勤怠実績締集計F].[社員CD]
    GROUP BY
         [W_DL_B_勤怠実績締集計F].[作成日時]
        ,[W_DL_B_勤怠実績締集計F].[AspitID]
        ,[W_DL_B_勤怠実績締集計F].[企業CD]
        ,[M_企業].[企業名称]
        ,[W_DL_B_勤怠実績締集計F].[年月]
        ,[M_社員].[表示用社員CD]
        ,[M_社員].[社員区分]
        ,ISNULL([M_社員].[氏名], '')
        ,ISNULL([M_社員].[入社年月日], '')
        ,ISNULL([M_社員].[退社年月日], '')
        ,ISNULL([M_社員].[店舗CD], 0)
        ,ISNULL([M_店舗].[店舗名称], '')
        ,ISNULL([M_社員].[部署CD], 0)
        ,ISNULL([M_部署].[部署名称], '')
        ,ISNULL([M_店舗].[地区CD], 0)
        ,ISNULL([M_地区].[地区名称], '')
        ,ISNULL([M_店舗].[業態CD], 0)
        ,ISNULL([M_業態].[業態名称], '')
        ,[M_社員].[給与区分]
        ,ISNULL([M_社員].[管理区分], 0)
        ,ISNULL(管理区分1.[管理区分名称], '')
        ,ISNULL([M_社員].[管理区分2], 0)
        ,ISNULL(管理区分2.[管理区分名称], '')
        ,ISNULL([M_社員].[管理区分3], 0)
        ,ISNULL(管理区分3.[管理区分名称], '')
        ,ISNULL([M_社員].[所定時間], 0)
        ,[M_勤怠基本].[締日]
        ,[M_勤怠基本].[月度ﾌﾗｸﾞ]
        ,[M_勤怠基本].[締日PA]
        ,[M_勤怠基本].[月度ﾌﾗｸﾞPA]
        ,[M_企業変形詳細].[労基限度_社員労働時間_週_月年換算]
        ,[M_企業変形詳細].[労基限度_PA労働時間_週_月年換算]
        ,店舗変形詳細.[労基限度_社員労働時間_週_月年換算]
        ,店舗変形詳細.[労基限度_PA労働時間_週_月年換算]
        ,勤怠実績締集計_累計.[人件費累計]
        ,[W_DL_B_勤怠実績締集計F].[時間外区分]
        ,[W_DL_B_勤怠実績締集計F].[定額残業時間]
        ,[W_DL_B_勤怠実績締集計F].[変形労働種別]
        ,[W_DL_B_勤怠実績締集計F].[月所定時間]
        ,[W_DL_B_勤怠実績締集計社員別F].[週40時間超過ﾌﾗｸﾞ]
        ,[W_DL_B_勤怠実績締集計F].[月度内研修者区分]
        ,[W_DL_B_勤怠実績締集計F].[新単価開始日]
        ,[W_DL_B_勤怠実績締集計F].[ﾏｽﾀ基本単価]
        ,[W_DL_B_勤怠実績締集計F].[ﾏｽﾀ新基本単価]

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

