if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VS_仕入伝票]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VS_仕入伝票]
GO


SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
--*************************************************************
--****** オブジェクト : ビュー [toho].[VS_仕入伝票]
--****** 更新履歴 　　: 2001/05/22 新規作成 yamamura.
--****** 更新履歴 　　: Rev 1.0.1 2001/11/15 部門名取得バグ修正 yamamura.
--****** 更新履歴 　　: Rev 1.1.1 2002/09/09 自社仕入先CD追加  Miyagi.
--****** 
--*************************************************************

CREATE VIEW VS_仕入伝票

AS

SELECT 
	S_仕入伝票HF.企業CD,
	S_仕入伝票HF.企業伝票番号,
	S_仕入伝票HF.元企業伝票番号,
	S_仕入伝票HF.仕入先伝票番号,
	S_仕入伝票HF.店舗CD,
	M_店舗.店舗名称,
	S_仕入伝票HF.部門CD,
	M_部門.部門名称, 
	S_仕入伝票HF.仕入先CD, 
	M_企業仕入先.自社仕入先CD,
	M_仕入先.仕入先略称, 
	S_仕入伝票HF.仕入先営業所CD, 
	M_仕入先営業所.営業所名称, 
	S_仕入伝票HF.科目CD, 
	M_科目.科目名称, 
	S_仕入伝票HF.発注日, 
	S_仕入伝票HF.仕入日,
	S_仕入伝票HF.精算仕入日,
	S_仕入伝票HF.検品区分,
	S_仕入伝票HF.伝票区分,
	S_仕入伝票HF.支払区分,
	S_仕入伝票HF.店舗伝票合計金額, 
	S_仕入伝票HF.店舗伝票外税対象金額, 
	S_仕入伝票HF.店舗伝票外税消費税金額, 
	S_仕入伝票HF.伝票合計金額, 
	S_仕入伝票HF.伝票外税対象金額, 
	S_仕入伝票HF.伝票外税消費税金額, 
	S_仕入伝票HF.検品日時,
	S_仕入伝票MF.行番号,
	S_仕入伝票MF.企業食材CD,
	M_企業食材.企業食材名称, 
	S_仕入伝票MF.業者食材CD,
	S_仕入伝票MF.発注数量,
	S_仕入伝票MF.出荷数量,
	S_仕入伝票MF.仕入数量,
	S_仕入伝票MF.店舗仕入単価,
	S_仕入伝票MF.店舗仕入金額,
	S_仕入伝票MF.仕入単価,
	S_仕入伝票MF.仕入金額
FROM ((((((((S_仕入伝票HF LEFT JOIN S_仕入伝票MF
ON 	S_仕入伝票HF.企業CD=S_仕入伝票MF.企業CD 
AND S_仕入伝票HF.企業伝票番号=S_仕入伝票MF.企業伝票番号)
LEFT JOIN M_店舗 ON S_仕入伝票HF.企業CD = M_店舗.企業CD 
	AND   S_仕入伝票HF.店舗CD = M_店舗.店舗CD)
LEFT JOIN M_部門 ON S_仕入伝票HF.企業CD = M_部門.企業CD 
	AND   S_仕入伝票HF.店舗CD = M_部門.店舗CD
	AND   S_仕入伝票HF.部門CD = M_部門.部門CD)
LEFT JOIN M_仕入先 ON S_仕入伝票HF.仕入先CD = M_仕入先.仕入先CD)
LEFT JOIN M_仕入先営業所 ON S_仕入伝票HF.仕入先CD = M_仕入先営業所.仕入先CD 
	AND   S_仕入伝票HF.仕入先営業所CD = M_仕入先営業所.営業所CD)
LEFT JOIN M_科目 ON S_仕入伝票HF.企業CD = M_科目.企業CD 
	AND   S_仕入伝票HF.科目CD = M_科目.科目CD)
LEFT JOIN M_企業食材 ON S_仕入伝票MF.企業CD= M_企業食材.企業CD 
	AND   S_仕入伝票MF.企業食材CD = M_企業食材.企業食材CD)
LEFT JOIN M_企業仕入先 ON S_仕入伝票HF.企業CD= M_企業仕入先.企業CD 
	AND   S_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD)

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

