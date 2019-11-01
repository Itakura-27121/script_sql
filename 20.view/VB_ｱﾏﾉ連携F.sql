--**********************************************************************************************************
--****** オブジェクト : ビュー [VB_ｱﾏﾉ連携F]
--****** 更新履歴 　　: 2006/02/13 新規作成 by toho大森
--****** 更新履歴 　　: 2006/03/23 60進での時間表示,および全見直し by 山村
--****** 更新履歴 　　: 2006/11/09 Rev 6.11.9 項目追加(通常労働時間,通常労働時間60,出勤回数)対応
--******              :                       まるめ誤差防止の為の処理を追加 by 安倍
--****** 更新履歴 　　: 2008/02/22 Rev 8.2.22 group by区修正：区分0件数,区分1件数をはずし、適用区分を追加 by M.Iiduka
--**********************************************************************************************************

if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VB_ｱﾏﾉ連携F]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VB_ｱﾏﾉ連携F]
GO

SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

CREATE VIEW VB_ｱﾏﾉ連携F
AS
SELECT
	企業CD,
	LEFT(CONVERT(varchar, 年月), 4) + RIGHT(CONVERT(varchar, 年月), 2) AS 年月YYYYMM,
	年月,
	社員CD,
	RIGHT('0000000' + CONVERT(VARCHAR,社員CD),8)社員CD_固定長,
	社員区分,
	氏名,
	SUM(実労働時間) 実労働時間,
	sum(実労働時間 - 残業時間) as 通常労働時間,
--	SUM(単価1時間) 単価1時間,
--	SUM(単価2時間) 単価2時間,
--	SUM(単価3時間) 単価3時間,
--	SUM(単価4時間) 単価4時間,
--	SUM(休憩1時間) 休憩1時間,
--	SUM(休憩2時間) 休憩2時間,
--	SUM(休憩3時間) 休憩3時間,
	SUM(残業時間) 残業時間,
--	普通SUM(残業時間),
--	SUM(単価1残業時間) 単価1残業時間,
--	SUM(単価2残業時間) 単価2残業時間,
--	SUM(単価3残業時間) 単価3残業時間,
--	SUM(単価4残業時間) 単価4残業時間,
	SUM(深夜時間) 深夜時間,
--	SUM(深夜残業時間) 深夜残業時間,
	SUM(早出時間) 早出時間,
	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(実労働時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(実労働時間)-convert(integer,FLOOR(SUM(実労働時間))))*60,0))),2) 実労働時間60,
	convert(varchar, convert(integer, floor(sum(実労働時間 - 残業時間)))) + right('0' + convert(varchar, convert(integer, round((sum(実労働時間 - 残業時間) - convert(integer, floor(sum(実労働時間 - 残業時間)))) * 60, 0))), 2) as 通常労働時間60,
--	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(単価1時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(単価1時間)-FLOOR(SUM(単価1時間)))*60,0))),2) 単価1時間60,
--	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(単価2時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(単価2時間)-FLOOR(SUM(単価2時間)))*60,0))),2) 単価2時間60,
--	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(単価3時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(単価3時間)-FLOOR(SUM(単価3時間)))*60,0))),2) 単価3時間60,
--	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(単価4時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(単価4時間)-FLOOR(SUM(単価4時間)))*60,0))),2) 単価4時間60,
--	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(休憩1時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(休憩1時間)-FLOOR(SUM(休憩1時間)))*60,0))),2) 休憩1時間60,
--	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(休憩2時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(休憩2時間)-FLOOR(SUM(休憩2時間)))*60,0))),2) 休憩2時間60,
--	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(休憩3時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(休憩3時間)-FLOOR(SUM(休憩3時間)))*60,0))),2) 休憩3時間60,
	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(残業時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(残業時間)-convert(integer, FLOOR(SUM(残業時間))))*60,0))),2) 残業時間60,
--	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(単価1残業時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(単価1残業時間)-FLOOR(SUM(単価1残業時間)))*60,0))),2) 単価1残業時間60,
--	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(単価2残業時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(単価2残業時間)-FLOOR(SUM(単価2残業時間)))*60,0))),2) 単価2残業時間60,
--	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(単価3残業時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(単価3残業時間)-FLOOR(SUM(単価3残業時間)))*60,0))),2) 単価3残業時間60,
--	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(単価4残業時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(単価4残業時間)-FLOOR(SUM(単価4残業時間)))*60,0))),2) 単価4残業時間60,
	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(深夜時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(深夜時間)-convert(integer,FLOOR(SUM(深夜時間))))*60,0))),2) 深夜時間60,
--	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(深夜残業時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(深夜残業時間)-FLOOR(SUM(深夜残業時間)))*60,0))),2) 深夜残業時間60,
	CONVERT(VARCHAR,CONVERT(INTEGER,FLOOR(SUM(早出時間)))) + RIGHT('0'+CONVERT(VARCHAR,CONVERT(INTEGER,ROUND((SUM(早出時間)-convert(integer,FLOOR(SUM(早出時間))))*60,0))),2) 早出時間60
	, sum(区分0件数 + 区分1件数) as 出勤回数

FROM B_勤怠締集計F

GROUP BY
	企業CD,
	年月,
	社員CD,
	社員区分,
	氏名
	--, 区分0件数
	--, 区分1件数
	,適用区分
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO



