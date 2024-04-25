if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_勤怠データDL_勤怠集計_六適用区分まとめ]') and OBJECTPROPERTY(id, N'IsView') = 1)
    drop view [dbo].[VB_勤怠データDL_勤怠集計_六適用区分まとめ]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/************************************************************************
 *  オブジェクト: [VB_勤怠データDL_勤怠集計_六適用区分まとめ]
 *  備考        : VTB_給与連携DL_勤怠集計_全適用区分まとめの勤怠DB版
 *              : このViewはパターン定義画面表示専用。
 *              : ダウンロード時には[VB_勤怠データDL_勤怠集計_六適用区分]を使用する。
 *              : [MNT_DLﾊﾟﾀｰﾝ全適用区分まとめ項目]も参照。
 *              : 
 *  更新履歴    : Rev 18.11.19 No.17_088 勤怠大改修PJ_2次（s-682） 新規作成 by 吉村
 *              : Rev 19.6.6 「ｶｳﾝﾄ金額応援合計」追加 by 高木
 *              : Rev 20.11.10 No.108 勤怠データダウンロードのパターン項目追加（s-1035） by 松尾
 *              : Rev 24.4.10 V2A9-477 勤怠データダウンロードにて[マスタ基本単価_当月度開始時点]項目を追加する件（s-1217） by 川上
 ************************************************************************/


CREATE VIEW VB_勤怠データDL_勤怠集計_六適用区分まとめ

AS

SELECT
     CONVERT(varchar(26), '') AS 作成日時
    ,CONVERT(nvarchar(60), '') AS AspitID
    ,CONVERT(numeric(8,0), 0) AS 企業CD
    ,CONVERT(varchar(50), '') AS 企業名称
    ,CONVERT(varchar(6), '') AS 年月YYYYMM
    ,CONVERT(varchar(7), '') AS 年月
    ,CONVERT(numeric(9,0), 0) AS 社員CD
    ,CONVERT(numeric(1,0), 0) AS 社員区分
    ,CONVERT(varchar(10), '') AS 社員区分名
    ,CONVERT(nvarchar(50), '') AS 氏名
    ,CONVERT(varchar(10), '') AS 入社年月日
    ,CONVERT(varchar(10), '') AS 退社年月日
    ,CONVERT(varchar(4), '') AS 適用区分
    ,CONVERT(numeric(5,0), 0) AS 通常回数
    ,CONVERT(numeric(19,4), 0) AS 通常時間
    ,CONVERT(numeric(5,0), 0) AS 休出回数
    ,CONVERT(numeric(19,4), 0) AS 休出時間
    ,CONVERT(numeric(5,0), 0) AS 公休回数
    ,CONVERT(numeric(19,4), 0) AS 公休時間
    ,CONVERT(numeric(5,0), 0) AS 有休回数
    ,CONVERT(numeric(19,4), 0) AS 有休時間
    ,CONVERT(numeric(5,0), 0) AS 代休回数
    ,CONVERT(numeric(19,4), 0) AS 代休時間
    ,CONVERT(numeric(5,0), 0) AS 欠勤回数
    ,CONVERT(numeric(19,4), 0) AS 欠勤時間
    ,CONVERT(numeric(5,0), 0) AS 忌引回数
    ,CONVERT(numeric(19,4), 0) AS 忌引時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分7回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分7時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分8回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分8時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分9回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分9時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分10回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分10時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分11回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分11時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分12回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分12時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分13回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分13時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分14回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分14時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分15回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分15時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分16回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分16時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分17回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分17時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分18回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分18時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分19回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分19時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分20回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分20時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分21回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分21時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分22回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分22時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分23回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分23時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分24回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分24時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分25回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分25時間
    ,CONVERT(numeric(5,0), 0) AS 勤務区分26回数
    ,CONVERT(numeric(19,4), 0) AS 勤務区分26時間
    ,CONVERT(numeric(9,0), 0) AS 出勤回数
    ,CONVERT(numeric(19,4), 0) AS 出勤時間
    ,CONVERT(numeric(19,4), 0) AS 実労働時間
    ,CONVERT(numeric(19,4), 0) AS 通常労働時間
    ,CONVERT(numeric(19,4), 0) AS 単価1時間
    ,CONVERT(numeric(19,4), 0) AS 単価2時間
    ,CONVERT(numeric(19,4), 0) AS 単価3時間
    ,CONVERT(numeric(19,4), 0) AS 単価4時間
    ,CONVERT(numeric(8,0), 0) AS 単価1金額
    ,CONVERT(numeric(8,0), 0) AS 単価2金額
    ,CONVERT(numeric(8,0), 0) AS 単価3金額
    ,CONVERT(numeric(8,0), 0) AS 単価4金額
    ,CONVERT(numeric(8,0), 0) AS 残業金額
    ,CONVERT(numeric(19,4), 0) AS 休憩1時間
    ,CONVERT(numeric(19,4), 0) AS 休憩2時間
    ,CONVERT(numeric(19,4), 0) AS 休憩3時間
    ,CONVERT(numeric(19,4), 0) AS 残業時間
    ,CONVERT(numeric(19,4), 0) AS 普通残業時間
    ,CONVERT(numeric(19,4), 0) AS 単価1残業時間
    ,CONVERT(numeric(19,4), 0) AS 単価2残業時間
    ,CONVERT(numeric(19,4), 0) AS 単価3残業時間
    ,CONVERT(numeric(19,4), 0) AS 単価4残業時間
    ,CONVERT(numeric(19,4), 0) AS 深夜時間
    ,CONVERT(numeric(19,4), 0) AS 深夜残業時間
    ,CONVERT(numeric(19,4), 0) AS 休出深夜残業時間
    ,CONVERT(numeric(19,4), 0) AS 休出残業時間
    ,CONVERT(numeric(19,4), 0) AS 早出時間
    ,CONVERT(numeric(19,4), 0) AS 遅刻時間
    ,CONVERT(numeric(19,4), 0) AS 早退時間
    ,CONVERT(numeric(19,4), 0) AS 遅刻早退時間
    ,CONVERT(numeric(19,4), 0) AS 算出労働時間
    ,CONVERT(numeric(19,4), 0) AS 算出残業時間
    ,CONVERT(numeric(8,0), 0) AS 人件費
    ,CONVERT(numeric(8,0), 0) AS 人件費累計
    ,CONVERT(numeric(8,0), 0) AS 調整金額1
    ,CONVERT(numeric(8,0), 0) AS 調整金額2
    ,CONVERT(numeric(8,0), 0) AS 調整金額3
    ,CONVERT(numeric(8,0), 0) AS 基本単価
    ,CONVERT(numeric(8,0), 0) AS 単価1
    ,CONVERT(numeric(8,0), 0) AS 単価2
    ,CONVERT(numeric(8,0), 0) AS 単価3
    ,CONVERT(numeric(8,0), 0) AS 単価4
    ,CONVERT(varchar(10), '') AS 新単価開始日
    ,CONVERT(numeric(8,0), 0) AS 新基本単価
    ,CONVERT(numeric(8,0), 0) AS 新単価1
    ,CONVERT(numeric(8,0), 0) AS 新単価2
    ,CONVERT(numeric(8,0), 0) AS 新単価3
    ,CONVERT(numeric(8,0), 0) AS 新単価4
    ,CONVERT(numeric(8,0), 0) AS ﾏｽﾀ日給
    ,CONVERT(numeric(8,0), 0) AS ﾏｽﾀ基本単価
    ,CONVERT(numeric(1,0), 0) AS ﾏｽﾀ単価UP適用区分
    ,CONVERT(numeric(8,0), 0) AS ﾏｽﾀ単価1
    ,CONVERT(numeric(8,0), 0) AS ﾏｽﾀ単価2
    ,CONVERT(numeric(8,0), 0) AS ﾏｽﾀ単価3
    ,CONVERT(numeric(8,0), 0) AS ﾏｽﾀ単価4
    ,CONVERT(numeric(8,0), 0) AS ﾏｽﾀ新日給
    ,CONVERT(numeric(8,0), 0) AS ﾏｽﾀ新基本単価
    ,CONVERT(numeric(1,0), 0) AS ﾏｽﾀ新単価UP適用区分
    ,CONVERT(numeric(8,0), 0) AS ﾏｽﾀ新単価1
    ,CONVERT(numeric(8,0), 0) AS ﾏｽﾀ新単価2
    ,CONVERT(numeric(8,0), 0) AS ﾏｽﾀ新単価3
    ,CONVERT(numeric(8,0), 0) AS ﾏｽﾀ新単価4
    ,CONVERT(numeric(3,0), 0) AS ｶｳﾝﾄ1
    ,CONVERT(numeric(3,0), 0) AS ｶｳﾝﾄ2
    ,CONVERT(numeric(3,0), 0) AS ｶｳﾝﾄ3
    ,CONVERT(numeric(3,0), 0) AS ｶｳﾝﾄ4
    ,CONVERT(numeric(3,0), 0) AS ｶｳﾝﾄ5
    ,CONVERT(numeric(19,4), 0) AS 交通費
    ,CONVERT(numeric(19,4), 0) AS 応援元交通費
    ,CONVERT(numeric(19,4), 0) AS 応援先交通費
    ,CONVERT(numeric(19,4), 0) AS ｶｳﾝﾄ金額1
    ,CONVERT(numeric(19,4), 0) AS ｶｳﾝﾄ金額2
    ,CONVERT(numeric(19,4), 0) AS ｶｳﾝﾄ金額3
    ,CONVERT(numeric(19,4), 0) AS ｶｳﾝﾄ金額4
    ,CONVERT(numeric(19,4), 0) AS ｶｳﾝﾄ金額5
    ,CONVERT(numeric(19,4), 0) AS ｶｳﾝﾄ金額合計
    ,CONVERT(numeric(3,0), 0) AS ｶｳﾝﾄ1応援
    ,CONVERT(numeric(3,0), 0) AS ｶｳﾝﾄ2応援
    ,CONVERT(numeric(3,0), 0) AS ｶｳﾝﾄ3応援
    ,CONVERT(numeric(3,0), 0) AS ｶｳﾝﾄ4応援
    ,CONVERT(numeric(3,0), 0) AS ｶｳﾝﾄ5応援
    ,CONVERT(numeric(19,4), 0) AS ｶｳﾝﾄ金額1応援
    ,CONVERT(numeric(19,4), 0) AS ｶｳﾝﾄ金額2応援
    ,CONVERT(numeric(19,4), 0) AS ｶｳﾝﾄ金額3応援
    ,CONVERT(numeric(19,4), 0) AS ｶｳﾝﾄ金額4応援
    ,CONVERT(numeric(19,4), 0) AS ｶｳﾝﾄ金額5応援
    ,CONVERT(numeric(19,4), 0) AS ｶｳﾝﾄ金額応援合計
    ,CONVERT(numeric(19,4), 0) AS 定額残業超過残業時間
    ,CONVERT(numeric(19,4), 0) AS 月変形超過労働時間
    ,CONVERT(numeric(19,4), 0) AS 週40時間超過所定内労働時間
    ,CONVERT(numeric(19,4), 0) AS 研修労働時間
    ,CONVERT(numeric(19,4), 0) AS 研修後労働時間
    ,CONVERT(numeric(8,0), 0) AS ﾏｽﾀ基本単価_当月度開始時点
    ,CONVERT(varchar(19), '') AS 更新日付
    ,CONVERT(varchar(10), '') AS 年月日
    ,CONVERT(numeric(4,0), 0) AS 店舗CD
    ,CONVERT(varchar(50), '') AS 店舗名称
    ,CONVERT(numeric(4,0), 0) AS 部署CD
    ,CONVERT(varchar(30), '') AS 部署名称
    ,CONVERT(numeric(4,0), 0) AS 所属店舗CD
    ,CONVERT(varchar(50), '') AS 所属店舗名称
    ,CONVERT(numeric(4,0), 0) AS 地区CD
    ,CONVERT(varchar(20), '') AS 地区名称
    ,CONVERT(numeric(4,0), 0) AS 業態CD
    ,CONVERT(varchar(20), '') AS 業態名称
    ,CONVERT(numeric(4,0), 0) AS 所属部署CD
    ,CONVERT(varchar(30), '') AS 所属部署名称
    ,CONVERT(numeric(1,0), 0) AS 給与区分
    ,CONVERT(varchar(4), '') AS 給与区分名
    ,CONVERT(numeric(2,0), 0) AS 管理区分
    ,CONVERT(varchar(50), '') AS 管理区分1名称
    ,CONVERT(numeric(2,0), 0) AS 管理区分2
    ,CONVERT(varchar(50), '') AS 管理区分2名称
    ,CONVERT(numeric(2,0), 0) AS 管理区分3
    ,CONVERT(varchar(50), '') AS 管理区分3名称
    ,CONVERT(numeric(19,4), 0) AS 所定時間


GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

