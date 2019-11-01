--*************************************************************
--****** オブジェクト : ビュー [toho].[VS_検品伝票項目制限有]
--****** 更新履歴 　　: 2012/04/16 新規作成 by 土井
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_検品伝票項目制限有') and sysstat & 0xf = 2)
	drop view VS_検品伝票項目制限有
GO

CREATE VIEW VS_検品伝票項目制限有

AS

SELECT 
	S_仕入伝票HF.仕入先CD,
	S_仕入伝票HF.仕入先営業所CD 営業所CD,
	S_仕入伝票HF.企業CD,
	M_企業.企業略称, 
	S_仕入伝票HF.企業伝票番号,
	S_仕入伝票HF.店舗CD,
	M_店舗.店舗名称,
	S_仕入伝票HF.精算仕入日,
	S_仕入伝票MF.業者食材CD,
	M_業者企業食材.業者食材名称, 
	CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN -S_仕入伝票MF.仕入数量 ELSE S_仕入伝票MF.仕入数量 END 仕入数量,
	S_仕入伝票MF.仕入単価,
	CASE WHEN S_仕入伝票HF.伝票区分 = 1 THEN -S_仕入伝票MF.仕入金額 ELSE S_仕入伝票MF.仕入金額 END 仕入金額
FROM (((((((S_仕入伝票HF LEFT JOIN S_仕入伝票MF
ON 	S_仕入伝票HF.企業CD=S_仕入伝票MF.企業CD 
AND S_仕入伝票HF.企業伝票番号=S_仕入伝票MF.企業伝票番号)
LEFT JOIN M_店舗 ON S_仕入伝票HF.企業CD = M_店舗.企業CD 
	AND   S_仕入伝票HF.店舗CD = M_店舗.店舗CD)
LEFT JOIN M_部門 ON S_仕入伝票HF.企業CD = M_部門.企業CD 
	AND   S_仕入伝票HF.店舗CD = M_部門.店舗CD
	AND   S_仕入伝票HF.部門CD = M_部門.部門CD)
LEFT JOIN M_企業 ON S_仕入伝票HF.企業CD = M_企業.企業CD)
LEFT JOIN M_仕入先営業所 ON S_仕入伝票HF.仕入先CD = M_仕入先営業所.仕入先CD 
	AND   S_仕入伝票HF.仕入先営業所CD = M_仕入先営業所.営業所CD)
LEFT JOIN M_科目 ON S_仕入伝票HF.企業CD = M_科目.企業CD 
	AND   S_仕入伝票HF.科目CD = M_科目.科目CD)
LEFT JOIN M_企業食材 ON S_仕入伝票MF.企業CD= M_企業食材.企業CD 
	AND   S_仕入伝票MF.企業CD = M_企業食材.企業CD
	AND   S_仕入伝票MF.企業食材CD = M_企業食材.企業食材CD
LEFT JOIN M_食材店舗単価 ON
	S_仕入伝票MF.企業CD = M_食材店舗単価.企業CD
	AND S_仕入伝票MF.企業食材CD = M_食材店舗単価.企業食材CD
	AND S_仕入伝票HF.店舗CD = M_食材店舗単価.店舗CD
LEFT JOIN M_食材地区単価 ON
	S_仕入伝票MF.企業CD = M_食材地区単価.企業CD
	AND S_仕入伝票MF.企業食材CD = M_食材地区単価.企業食材CD
	AND M_店舗.地区CD = M_食材地区単価.地区CD
LEFT JOIN M_業者企業食材 ON 
	CASE WHEN M_食材店舗単価.新仕入先開始日 IS NOT NULL THEN
		CASE WHEN S_仕入伝票HF.精算仕入日 <= M_食材店舗単価.新仕入先開始日 THEN
			M_食材店舗単価.旧食材ID ELSE M_食材店舗単価.新食材ID END
	ELSE
		CASE WHEN M_食材地区単価.新仕入先開始日 IS NOT NULL THEN
			CASE WHEN S_仕入伝票HF.精算仕入日 <= M_食材地区単価.新仕入先開始日 THEN
				M_食材地区単価.旧食材ID ELSE M_食材地区単価.新食材ID END
		ELSE
			CASE WHEN S_仕入伝票HF.精算仕入日 <= M_企業食材.新仕入先開始日 THEN
				M_企業食材.旧食材ID ELSE M_企業食材.新食材ID END END END = M_業者企業食材.食材ID
	 AND S_仕入伝票HF.仕入先CD=M_業者企業食材.業者CD)

GO
