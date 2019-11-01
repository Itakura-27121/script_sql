--*************************************************************
--****** オブジェクト : View [VP_担当業務設定]
--****** 更新履歴 　　: 2007/10/02 新規作成 By 大庭
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VP_担当業務設定') and sysstat & 0xf = 2)
	drop view VP_担当業務設定
GO

CREATE VIEW VP_担当業務設定

AS

SELECT
	VP_社員.企業CD,
	VP_社員.店舗CD,
	M_担当業務設定.従業員CD as 社員CD,
	M_担当業務設定.業務CD,
	主業務区分,
	VP_社員.応援区分
	
FROM VP_社員

INNER JOIN M_担当業務設定
	ON   VP_社員.企業CD = M_担当業務設定.企業CD 
	AND  VP_社員.社員CD = M_担当業務設定.従業員CD

group by VP_社員.企業CD,
	VP_社員.店舗CD,
	M_担当業務設定.従業員CD ,
	M_担当業務設定.業務CD,
	主業務区分,
	VP_社員.応援区分

GO



