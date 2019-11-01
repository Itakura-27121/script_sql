--*************************************************************
--****** オブジェクト : View [VB_勤怠連携CSVDL]
--****** 更新履歴     : 2008/02/14 Rev.8.2.14 新規作成 M.Iiduka
--******
--*************************************************************
if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_勤怠連携CSVDL]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VB_勤怠連携CSVDL]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

CREATE VIEW VB_勤怠連携CSVDL
AS
SELECT
	企業CD,
	適用区分,
	LEFT(CONVERT(VARCHAR, 年月), 4) + RIGHT(CONVERT(VARCHAR, 年月), 2) AS 年月YYYYMM,
	年月,
	社員CD,
	RIGHT('0000000' + CONVERT(VARCHAR,社員CD),8) AS 社員CD_固定長,
	社員区分,
	氏名,
	SUM(実労働時間) 実労働時間,
	SUM(実労働時間 - 残業時間) AS 通常労働時間,
	SUM(残業時間) 残業時間,
	SUM(深夜時間) 深夜時間,
	SUM(深夜残業時間) AS 深夜残業時間,
	SUM(早出時間) AS 早出時間,
	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(実労働時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(実労働時間)-convert(INTEGER,FLOOR(SUM(実労働時間))))*60,0))),2) AS 実労働時間60,
	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(実労働時間 - 残業時間)))) + RIGHT('0' + CONVERT(VARCHAR, CONVERT(INTEGER, ROUND((SUM(実労働時間 - 残業時間) - convert(INTEGER, FLOOR(SUM(実労働時間 - 残業時間)))) * 60, 0))), 2) AS 通常労働時間60,
	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(残業時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(残業時間)-convert(INTEGER, FLOOR(SUM(残業時間))))*60,0))),2) AS 残業時間60,
	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(深夜時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(深夜時間)-convert(INTEGER,FLOOR(SUM(深夜時間))))*60,0))),2) AS 深夜時間60,
	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(深夜残業時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(深夜残業時間)-FLOOR(SUM(深夜残業時間)))*60,0))),2) AS 深夜残業時間60,
	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(早出時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(早出時間)-convert(INTEGER,FLOOR(SUM(早出時間))))*60,0))),2) AS 早出時間60,
	SUM(区分0件数 + 区分1件数) AS 出勤回数,
	SUM(ｶｳﾝﾄ1) AS ｶｳﾝﾄ1,
	SUM(ｶｳﾝﾄ2) AS ｶｳﾝﾄ2,
	SUM(ｶｳﾝﾄ3) AS ｶｳﾝﾄ3

FROM B_勤怠締集計F

GROUP BY
	企業CD,
	適用区分,
	年月,
	社員CD,
	社員区分,
	氏名
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

