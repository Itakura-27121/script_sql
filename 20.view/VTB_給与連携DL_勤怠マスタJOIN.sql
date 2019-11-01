if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VTB_給与連携DL_勤怠マスタJOIN]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VTB_給与連携DL_勤怠マスタJOIN]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--*************************************************************
--****** オブジェクト : [VTB_給与連携DL_勤怠マスタJOIN]
--****** 更新履歴     : 2011/11/07 Rev 11.11.07 新規作成 by 飯塚
--*************************************************************

CREATE VIEW VTB_給与連携DL_勤怠マスタJOIN

AS

SELECT 
	B_勤怠F.[企業CD] AS 企業CD,
	B_勤怠F.[社員CD] AS 社員CD,
	B_勤怠F.[年月日] AS 年月日,
	B_勤怠F.[店舗CD] AS 店舗CD,
	B_勤怠F.[部署CD] AS 部署CD,
	B_勤怠F.[勤務区分] AS 勤務区分,
	B_勤怠F.[打刻出勤時間] AS 打刻出勤時間,
	B_勤怠F.[打刻退勤時間] AS 打刻退勤時間,
	B_勤怠F.[打刻休憩1開始時間] AS 打刻休憩1開始時間,
	B_勤怠F.[打刻休憩1終了時間] AS 打刻休憩1終了時間,
	B_勤怠F.[打刻休憩2開始時間] AS 打刻休憩2開始時間,
	B_勤怠F.[打刻休憩2終了時間] AS 打刻休憩2終了時間,
	B_勤怠F.[打刻休憩3開始時間] AS 打刻休憩3開始時間,
	B_勤怠F.[打刻休憩3終了時間] AS 打刻休憩3終了時間,
	B_勤怠F.[出勤時間] AS 出勤時間,
	B_勤怠F.[退勤時間] AS 退勤時間,
	B_勤怠F.[休憩1開始時間] AS 休憩1開始時間,
	B_勤怠F.[休憩1終了時間] AS 休憩1終了時間,
	B_勤怠F.[休憩2開始時間] AS 休憩2開始時間,
	B_勤怠F.[休憩2終了時間] AS 休憩2終了時間,
	B_勤怠F.[休憩3開始時間] AS 休憩3開始時間,
	B_勤怠F.[休憩3終了時間] AS 休憩3終了時間,
	B_勤怠F.[実労働時間] AS 実労働時間,
	B_勤怠F.[単価1時間] AS 単価1時間,
	B_勤怠F.[単価2時間] AS 単価2時間,
	B_勤怠F.[単価3時間] AS 単価3時間,
	B_勤怠F.[単価4時間] AS 単価4時間,
	B_勤怠F.[休憩1時間] AS 休憩1時間,
	B_勤怠F.[休憩2時間] AS 休憩2時間,
	B_勤怠F.[休憩3時間] AS 休憩3時間,
	B_勤怠F.[残業時間] AS 残業時間,
	B_勤怠F.[単価1残業時間] AS 単価1残業時間,
	B_勤怠F.[単価2残業時間] AS 単価2残業時間,
	B_勤怠F.[単価3残業時間] AS 単価3残業時間,
	B_勤怠F.[単価4残業時間] AS 単価4残業時間,
	B_勤怠F.[普通残業時間] AS 普通残業時間,
	B_勤怠F.[深夜時間] AS 深夜時間,
	B_勤怠F.[深夜残業時間] AS 深夜残業時間,
	B_勤怠F.[休出残業時間] AS 休出残業時間,
	B_勤怠F.[早出時間] AS 早出時間,
	B_勤怠F.[遅刻時間] AS 遅刻時間,
	B_勤怠F.[早退時間] AS 早退時間 ,
	B_勤怠F.[入力店舗CD] AS 入力店舗CD,
	B_勤怠F.[応援ﾌﾗｸﾞ] AS 応援ﾌﾗｸﾞ,
	B_勤怠F.[人件費] AS 人件費,
	B_勤怠F.[ｶｳﾝﾄ1] AS ｶｳﾝﾄ1,
	B_勤怠F.[ｶｳﾝﾄ2] AS ｶｳﾝﾄ2,
	B_勤怠F.[ｶｳﾝﾄ3] AS ｶｳﾝﾄ3,
	B_勤怠F.[備考] AS 備考,
	B_勤怠F.[ﾕｰｻﾞID] AS ﾕｰｻﾞID,
	B_勤怠F.[更新日付] AS 更新日付,
--↑ここまでが勤怠Fに持つ項目
	CASE WHEN B_勤怠F.[勤務区分]=0 OR B_勤怠F.[勤務区分]=1 THEN 1 ELSE 0 END AS 出勤回数,
	CASE WHEN B_勤怠F.[勤務区分]=2 THEN 1 ELSE 0 END AS 公休回数,
	CASE WHEN B_勤怠F.[勤務区分]=3 THEN 1 ELSE 0 END AS 有休回数,
	CASE WHEN B_勤怠F.[勤務区分]=4 THEN 1 ELSE 0 END AS 代休回数,
	CASE WHEN B_勤怠F.[勤務区分]=5 THEN 1 ELSE 0 END AS 欠勤回数,
	CASE WHEN B_勤怠F.[勤務区分]=6 THEN 1 ELSE 0 END AS 忌引回数,
	CASE WHEN B_勤怠F.[勤務区分]=7 THEN 1 ELSE 0 END AS 勤務区分7回数,
	CASE WHEN B_勤怠F.[勤務区分]=8 THEN 1 ELSE 0 END AS 勤務区分8回数,
	CASE WHEN B_勤怠F.[勤務区分]=9 THEN 1 ELSE 0 END AS 勤務区分9回数,
	CASE WHEN M_勤怠基本勤務区分設定_企業.区分 IS NOT NULL THEN M_勤怠基本勤務区分設定_企業.名称 ELSE  M_勤怠基本勤務区分設定0.名称 END AS 勤務区分名称,
	B_勤怠ｻﾌﾞF.[ｶｳﾝﾄ金額1] AS ｶｳﾝﾄ金額1,
	B_勤怠ｻﾌﾞF.[ｶｳﾝﾄ金額2] AS ｶｳﾝﾄ金額2,
	B_勤怠ｻﾌﾞF.[ｶｳﾝﾄ金額3] AS ｶｳﾝﾄ金額3,
	B_勤怠ｻﾌﾞF.[交通費] AS 交通費,
	M_社員.[氏名] AS 氏名,
	M_社員.[社員区分] AS 社員区分,
	M_社員.[管理区分] AS 管理区分,
	M_社員.[管理区分2] AS 管理区分2,
	M_社員.[管理区分3] AS 管理区分3,
	CASE WHEN B_勤怠F.[年月日] >= M_社員.[新単価開始日] THEN M_社員.[新基本単価] ELSE M_社員.[基本単価] END AS 基本単価,
	CASE WHEN B_勤怠F.[年月日] >= M_社員.[新単価開始日] THEN M_社員.[新日給] ELSE M_社員.[日給] END AS 日給,
	CASE WHEN B_勤怠F.[年月日] >= M_社員.[新単価開始日] THEN M_社員.[新月給] ELSE M_社員.[月給] END AS 月給,
	M_管理区分1.[管理区分名称] AS 管理区分1名称,
	M_管理区分2.[管理区分名称] AS 管理区分2名称,
	M_管理区分3.[管理区分名称] AS 管理区分3名称,
	M_地区.[地区名称] AS 地区名称,
	M_業態.[業態名称] AS 業態名称,
	M_店舗.[店舗名称] AS 店舗名称

FROM B_勤怠F

LEFT JOIN B_勤怠ｻﾌﾞF
ON  B_勤怠F.企業CD = B_勤怠ｻﾌﾞF.企業CD
AND B_勤怠F.社員CD = B_勤怠ｻﾌﾞF.社員CD
AND B_勤怠F.年月日 = B_勤怠ｻﾌﾞF.年月日

LEFT JOIN M_社員
ON  B_勤怠F.企業CD = M_社員.企業CD
AND B_勤怠F.社員CD = M_社員.社員CD

LEFT JOIN M_管理区分 M_管理区分1
ON  M_社員.企業CD = M_管理区分1.企業CD
AND M_社員.管理区分 = M_管理区分1.管理区分CD

LEFT JOIN M_管理区分 M_管理区分2
ON  M_社員.企業CD = M_管理区分2.企業CD
AND M_社員.管理区分2 = M_管理区分2.管理区分CD

LEFT JOIN M_管理区分 M_管理区分3
ON  M_社員.企業CD = M_管理区分3.企業CD
AND M_社員.管理区分3 = M_管理区分3.管理区分CD

LEFT JOIN M_店舗
ON  B_勤怠F.企業CD = M_店舗.企業CD
AND B_勤怠F.店舗CD = M_店舗.店舗CD

LEFT JOIN M_地区
ON  M_店舗.企業CD = M_地区.企業CD
AND M_店舗.地区CD = M_地区.地区CD

LEFT JOIN M_業態
ON  M_店舗.企業CD = M_業態.企業CD
AND M_店舗.業態CD = M_業態.業態CD

LEFT JOIN (SELECT * FROM M_勤怠基本勤務区分設定 WHERE 企業CD=0) M_勤怠基本勤務区分設定0
ON B_勤怠F.勤務区分 = M_勤怠基本勤務区分設定0.区分

LEFT JOIN M_勤怠基本勤務区分設定 M_勤怠基本勤務区分設定_企業
ON  B_勤怠F.企業CD = M_勤怠基本勤務区分設定_企業.企業CD
AND B_勤怠F.勤務区分 = M_勤怠基本勤務区分設定_企業.区分

--↓↓↓暫定対応：公休は省く 2011/11/14
WHERE B_勤怠F.[勤務区分] <> 2
--↑↑↑暫定対応：公休は省く 2011/11/14

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
