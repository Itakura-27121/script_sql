if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VS_仕入実績DL]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VS_仕入実績DL]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--*************************************************************
--****** オブジェクト   : ビュー [toho].[VS_仕入実績DL]
--****** 更新履歴       : 2004/10/04 Rev 4.10.4 新規作成 yamamura.
--******                : 2007/04/11 Rev7.4.4   伝票区分の項目順を変更 by 安倍
--******                : 2009/05/19 Rev9.5.19  単位、規格の項目を追加 by 東嶋
--******                : 2009/06/16 Rev9.6.16  バグ(M_業者企業食材のJOIN条件)修正 by 山村
--******                : 2010/06/24 Rev10.6.24 更新日付、仕入先営業所CD、仕入先営業所名称の項目を追加 by oisi
--******                : 2011/02/09 Rev11.2.9  店舗伝票外税消費税金額、伝票外税消費税金額の項目を追加 by 鈴木
--******                : 2011/02/14 Rev11.2.9  店舗伝票外税対象金額、伝票外税対象金額の項目を追加 by M.Iiduka
--******                : 2011/02/28 Rev11.2.28  部門名称NULL対応 by Yamamura
--******                : 2012/10/01 Rev12.10.1 返品伝票の仕入数量をマイナス出力 by Yamamura
--******                : 2013/01/24 Rev13.1.24 納品先追加対応(広島駅弁当) by 福岡
--*************************************************************

CREATE VIEW VS_仕入実績DL

AS

SELECT 
	S_仕入伝票HF.企業CD,
	M_企業.企業名称,
	M_地区.地区CD,
	M_地区.地区名称,
	M_業態.業態CD,
	M_業態.業態名称,
	S_仕入伝票HF.店舗CD,
	M_店舗.店舗名称,
	S_仕入伝票HF.部門CD,
	IsNull(M_部門.部門名称,'') AS 部門名称,
	S_仕入伝票HF.仕入先CD,
	M_企業仕入先.自社仕入先CD,
	M_仕入先.仕入先略称,
	M_仕入先営業所.営業所CD AS 仕入先営業所CD,
	M_仕入先営業所.営業所名称 AS 仕入先営業所名称,
	S_仕入伝票HF.科目CD,
	M_科目.科目名称,
	S_仕入伝票HF.企業伝票番号,
	S_仕入伝票HF.元企業伝票番号,
	S_仕入伝票HF.伝票区分,
	S_仕入伝票HF.発注日,
	S_仕入伝票HF.仕入日,
	S_仕入伝票HF.精算仕入日,
	S_仕入伝票MF.行番号,
	M_企業食材.大分類CD,
	M_大分類.大分類名称,
	M_企業食材.中分類CD,
	M_中分類.中分類名称,
	S_仕入伝票MF.企業食材CD,
	M_企業食材.企業食材名称,
	M_業者企業食材.規格,
	S_仕入伝票MF.業者食材CD,
	S_仕入伝票MF.発注数量,
--	S_仕入伝票MF.仕入数量,
	CASE WHEN S_仕入伝票HF.伝票区分=1 THEN -S_仕入伝票MF.仕入数量 ELSE S_仕入伝票MF.仕入数量 END 仕入数量,
	M_単位.単位名称 単価単位,
	S_仕入伝票MF.店舗仕入単価,
	CASE WHEN S_仕入伝票HF.伝票区分=1 THEN -S_仕入伝票MF.店舗仕入金額 ELSE S_仕入伝票MF.店舗仕入金額 END 店舗仕入金額,
	S_仕入伝票MF.仕入単価,
	CASE WHEN S_仕入伝票HF.伝票区分=1 THEN -S_仕入伝票MF.仕入金額 ELSE S_仕入伝票MF.仕入金額 END 仕入金額,
	M_企業食材.自社管理項目 AS 自社管理項目,
	M_納品先.納品先CD AS 納品先CD,
	M_納品先.納品先名称 AS 納品先名称,
	M_納品先.納品先住所 AS 納品先住所,
	S_仕入伝票HF.更新日付,
	CASE WHEN S_仕入伝票HF.伝票区分=1 THEN -S_仕入伝票HF.店舗伝票外税対象金額 ELSE S_仕入伝票HF.店舗伝票外税対象金額 END 店舗伝票外税対象金額,
	CASE WHEN S_仕入伝票HF.伝票区分=1 THEN -S_仕入伝票HF.伝票外税対象金額 ELSE S_仕入伝票HF.伝票外税対象金額 END 伝票外税対象金額,
	CASE WHEN S_仕入伝票HF.伝票区分=1 THEN -S_仕入伝票HF.店舗伝票外税消費税金額 ELSE S_仕入伝票HF.店舗伝票外税消費税金額 END 店舗伝票外税消費税金額,
	CASE WHEN S_仕入伝票HF.伝票区分=1 THEN -S_仕入伝票HF.伝票外税消費税金額 ELSE S_仕入伝票HF.伝票外税消費税金額 END 伝票外税消費税金額
	
FROM S_仕入伝票HF
LEFT JOIN S_仕入伝票MF
	 ON S_仕入伝票HF.企業CD=S_仕入伝票MF.企業CD
	AND S_仕入伝票HF.企業伝票番号=S_仕入伝票MF.企業伝票番号
LEFT JOIN M_企業 ON S_仕入伝票HF.企業CD = M_企業.企業CD
LEFT JOIN M_店舗 ON S_仕入伝票HF.企業CD = M_店舗.企業CD
	AND   S_仕入伝票HF.店舗CD = M_店舗.店舗CD
LEFT JOIN M_業態 ON M_店舗.企業CD = M_業態.企業CD
	AND   M_店舗.業態CD = M_業態.業態CD
LEFT JOIN M_地区 ON M_店舗.企業CD = M_地区.企業CD
	AND   M_店舗.地区CD = M_地区.地区CD
LEFT JOIN M_部門 ON S_仕入伝票HF.企業CD = M_部門.企業CD
	AND   S_仕入伝票HF.店舗CD = M_部門.店舗CD
	AND   S_仕入伝票HF.部門CD = M_部門.部門CD
LEFT JOIN M_仕入先 ON S_仕入伝票HF.仕入先CD = M_仕入先.仕入先CD
LEFT JOIN M_仕入先営業所
	 ON S_仕入伝票HF.仕入先CD = M_仕入先営業所.仕入先CD
	AND S_仕入伝票HF.仕入先営業所CD = M_仕入先営業所.営業所CD
LEFT JOIN M_科目 ON S_仕入伝票HF.企業CD = M_科目.企業CD
	AND   S_仕入伝票HF.科目CD = M_科目.科目CD
LEFT JOIN M_企業食材 ON S_仕入伝票MF.企業CD= M_企業食材.企業CD
	AND   S_仕入伝票MF.企業食材CD = M_企業食材.企業食材CD
LEFT JOIN M_大分類 ON M_企業食材.企業CD= M_大分類.企業CD
	AND   M_企業食材.大分類CD = M_大分類.大分類CD
LEFT JOIN M_中分類 ON M_企業食材.企業CD= M_中分類.企業CD
	AND   M_企業食材.大分類CD = M_中分類.大分類CD
	AND   M_企業食材.中分類CD = M_中分類.中分類CD
LEFT JOIN M_企業仕入先 ON S_仕入伝票HF.企業CD= M_企業仕入先.企業CD
	AND   S_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD
LEFT JOIN M_業者企業食材
	 ON   S_仕入伝票HF.企業CD= M_業者企業食材.企業CD
	AND   S_仕入伝票HF.仕入先CD = M_業者企業食材.業者CD
	AND   S_仕入伝票MF.業者食材CD = M_業者企業食材.業者食材CD
LEFT JOIN M_単位
	 ON   M_業者企業食材.単価単位=M_単位.単位CD
LEFT JOIN M_納品先部門関連付け
	ON S_仕入伝票HF.企業CD = M_納品先部門関連付け.企業CD
	AND S_仕入伝票HF.店舗CD = M_納品先部門関連付け.店舗CD
	AND S_仕入伝票HF.部門CD = M_納品先部門関連付け.部門CD
LEFT JOIN M_納品先
        ON M_納品先部門関連付け.企業CD = M_納品先.企業CD
        AND M_納品先部門関連付け.納品先CD = M_納品先.納品先CD

WHERE S_仕入伝票HF.伝票区分<>2

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

