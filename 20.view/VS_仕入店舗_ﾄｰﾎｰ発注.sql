IF EXISTS (SELECT * FROM dbo.sysobjects WHERE id = object_id(N'[dbo].[VS_仕入店舗_ﾄｰﾎｰ発注]') AND OBJECTPROPERTY(id, N'IsView') = 1)
    DROP VIEW [dbo].[VS_仕入店舗_ﾄｰﾎｰ発注]
GO


SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [VS_仕入店舗_ﾄｰﾎｰ発注]
AS
/************************************************************************
 *  オブジェクト: [VS_仕入店舗_ﾄｰﾎｰ発注]
 *  備考        : [VS_仕入_ﾄｰﾎｰ発注]から、本部価格を削除した店舗ログオン用のビュー。
 *  更新履歴    : Rev 24.1.17  V2A9-861 トーホー様買掛システム（2次フェーズ）（s-1263）　by 山下
 ************************************************************************/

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
	S_ﾄｰﾎｰ発注伝票付加情報HF.伝票種別,
	S_ﾄｰﾎｰ発注伝票付加情報HF.発注NO,
	S_ﾄｰﾎｰ発注伝票付加情報HF.直送先名称,
	S_ﾄｰﾎｰ発注伝票付加情報HF.直送先郵便番号,
	S_ﾄｰﾎｰ発注伝票付加情報HF.直送先住所,
	S_ﾄｰﾎｰ発注伝票付加情報HF.直送先電話番号,
	S_ﾄｰﾎｰ発注伝票付加情報HF.直送備考,
	S_ﾄｰﾎｰ発注伝票付加情報HF.帳合仕入先CD 
FROM (((((((((S_仕入伝票HF LEFT JOIN S_仕入伝票MF 
ON  S_仕入伝票HF.企業CD=S_仕入伝票MF.企業CD 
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
LEFT JOIN S_ﾄｰﾎｰ発注伝票付加情報HF ON S_ﾄｰﾎｰ発注伝票付加情報HF.企業CD = S_仕入伝票HF.企業CD 
    AND S_ﾄｰﾎｰ発注伝票付加情報HF.企業伝票番号 = S_仕入伝票HF.企業伝票番号)

UNION 

SELECT 
    BK_仕入伝票HF.企業CD,
    BK_仕入伝票HF.企業伝票番号,
    BK_仕入伝票HF.元企業伝票番号,
    BK_仕入伝票HF.仕入先伝票番号,
    BK_仕入伝票HF.店舗CD,
    M_店舗.店舗名称,
    BK_仕入伝票HF.部門CD,
    M_部門.部門名称,
    BK_仕入伝票HF.仕入先CD,
    M_企業仕入先.自社仕入先CD,
    M_仕入先.仕入先略称,
    BK_仕入伝票HF.仕入先営業所CD,
    M_仕入先営業所.営業所名称,
    BK_仕入伝票HF.科目CD,
    M_科目.科目名称,
    BK_仕入伝票HF.発注日,
    BK_仕入伝票HF.仕入日,
    BK_仕入伝票HF.精算仕入日,
    BK_仕入伝票HF.検品区分,
    BK_仕入伝票HF.伝票区分,
    BK_仕入伝票HF.支払区分,
    BK_仕入伝票HF.店舗伝票合計金額,
    BK_仕入伝票HF.店舗伝票外税対象金額,
    BK_仕入伝票HF.店舗伝票外税消費税金額,
    BK_仕入伝票HF.検品日時,
    BK_仕入伝票MF.行番号,
    BK_仕入伝票MF.企業食材CD,
    M_企業食材.企業食材名称,
    BK_仕入伝票MF.業者食材CD,
    BK_仕入伝票MF.発注数量,
    BK_仕入伝票MF.出荷数量,
    BK_仕入伝票MF.仕入数量,
    BK_仕入伝票MF.店舗仕入単価,
    BK_仕入伝票MF.店舗仕入金額, 
	S_ﾄｰﾎｰ発注伝票付加情報HF.伝票種別,
	S_ﾄｰﾎｰ発注伝票付加情報HF.発注NO,
	S_ﾄｰﾎｰ発注伝票付加情報HF.直送先名称,
	S_ﾄｰﾎｰ発注伝票付加情報HF.直送先郵便番号,
	S_ﾄｰﾎｰ発注伝票付加情報HF.直送先住所,
	S_ﾄｰﾎｰ発注伝票付加情報HF.直送先電話番号,
	S_ﾄｰﾎｰ発注伝票付加情報HF.直送備考,
	S_ﾄｰﾎｰ発注伝票付加情報HF.帳合仕入先CD  
FROM (((((((((BK_仕入伝票HF LEFT JOIN BK_仕入伝票MF 
ON  BK_仕入伝票HF.企業CD=BK_仕入伝票MF.企業CD 
AND BK_仕入伝票HF.企業伝票番号=BK_仕入伝票MF.企業伝票番号) 
LEFT JOIN M_店舗 ON BK_仕入伝票HF.企業CD = M_店舗.企業CD 
    AND   BK_仕入伝票HF.店舗CD = M_店舗.店舗CD)
LEFT JOIN M_部門 ON BK_仕入伝票HF.企業CD = M_部門.企業CD 
    AND   BK_仕入伝票HF.店舗CD = M_部門.店舗CD 
    AND   BK_仕入伝票HF.部門CD = M_部門.部門CD) 
LEFT JOIN M_仕入先 ON BK_仕入伝票HF.仕入先CD = M_仕入先.仕入先CD) 
LEFT JOIN M_仕入先営業所 ON BK_仕入伝票HF.仕入先CD = M_仕入先営業所.仕入先CD 
    AND   BK_仕入伝票HF.仕入先営業所CD = M_仕入先営業所.営業所CD) 
LEFT JOIN M_科目 ON BK_仕入伝票HF.企業CD = M_科目.企業CD 
    AND   BK_仕入伝票HF.科目CD = M_科目.科目CD) 
LEFT JOIN M_企業食材 ON BK_仕入伝票MF.企業CD= M_企業食材.企業CD 
    AND   BK_仕入伝票MF.企業食材CD = M_企業食材.企業食材CD) 
LEFT JOIN M_企業仕入先 ON BK_仕入伝票HF.企業CD= M_企業仕入先.企業CD 
    AND   BK_仕入伝票HF.仕入先CD = M_企業仕入先.仕入先CD) 
LEFT JOIN S_ﾄｰﾎｰ発注伝票付加情報HF ON S_ﾄｰﾎｰ発注伝票付加情報HF.企業CD = BK_仕入伝票HF.企業CD 
    AND S_ﾄｰﾎｰ発注伝票付加情報HF.企業伝票番号 = BK_仕入伝票HF.企業伝票番号)


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

