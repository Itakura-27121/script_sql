--*************************************************************
--****** オブジェクト : View [VA_宅配売上伝票_値割引実績MF]
--****** 更新履歴 　　: 2009/07/09 新規作成 By 大庭
--******          　　: Rev 19.7.23  No.18_055 宅配システム軽減税率対応(s-888) by 末永
--******  
--*************************************************************
if exists (select * from sysobjects where id = object_id('VA_宅配売上伝票_値割引実績MF') and sysstat & 0xf = 2)
	drop view VA_宅配売上伝票_値割引実績MF
GO


CREATE VIEW VA_宅配売上伝票_値割引実績MF

AS
select 
	A_値割引MF.企業CD,
	M_企業.企業名称,
	M_業態.業態CD,
	M_業態.業態名称,
	M_地区.地区CD,
	M_地区.地区名称,
	A_値割引MF.店舗CD,
	M_店舗.店舗名称,
	A_宅配売上伝票HF.顧客CD,
	A_宅配売上伝票HF.地域CD,
	M_店舗住所.地域名称,
	A_値割引MF.売上伝票番号,
	A_値割引MF.売上日,
	A_値割引MF.行番号,
	A_値割引MF.ｻﾌﾞ行番号,
	A_値割引MF.押下順,
	A_値割引MF.ｸｰﾎﾟﾝ番号,
	A_値割引MF.ｸｰﾎﾟﾝ名称,
	A_値割引MF.ｸｰﾎﾟﾝ対象,
	A_値割引MF.ﾁﾗｼ識別番号,
	isnull(M_店舗販促ﾁﾗｼ.ﾁﾗｼ名称, isnull(M_業態販促ﾁﾗｼ.ﾁﾗｼ名称, M_企業販促ﾁﾗｼ.ﾁﾗｼ名称)) as ﾁﾗｼ名称,
	A_宅配売上伝票MF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
	A_宅配売上伝票MF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
	A_宅配売上伝票MF.ﾒﾆｭｰ部門CD,
	A_宅配売上伝票MF.ﾒﾆｭｰ部門名称,
	A_宅配売上伝票MF.商品CD,
	A_宅配売上伝票MF.商品名称,
	A_宅配売上伝票MF.設定CD1,
	A_宅配売上伝票MF.設定名称1,
	A_宅配売上伝票MF.設定CD2,
	A_宅配売上伝票MF.設定名称2,
	A_宅配売上伝票MF.設定CD3,
	A_宅配売上伝票MF.ﾄｯﾋﾟﾝｸﾞﾌﾗｸﾞ,
	A_値割引MF.値割引金額,
	A_値割引MF.値割引区分,
	A_値割引MF.値割引割合,
	A_値割引MF.ﾕｰｻﾞID,
	A_宅配売上伝票HF.取消ﾌﾗｸﾞ,
	A_値割引MF.店舗CD AS ASPIT店舗CD

from A_宅配売上伝票_値割引実績MF A_値割引MF
left join A_宅配売上伝票MF 
	on  A_値割引MF.企業CD = A_宅配売上伝票MF.企業CD
	and A_値割引MF.店舗CD = A_宅配売上伝票MF.店舗CD
	and A_値割引MF.売上伝票番号 = A_宅配売上伝票MF.売上伝票番号
	and A_値割引MF.売上日 = A_宅配売上伝票MF.売上日
	and A_値割引MF.行番号 = A_宅配売上伝票MF.行番号

inner join M_企業
	on  A_値割引MF.企業CD = M_企業.企業CD

inner join M_店舗
	on  A_値割引MF.企業CD = M_店舗.企業CD
	and A_値割引MF.店舗CD = M_店舗.店舗CD

inner join M_業態
	on  M_店舗.企業CD = M_業態.企業CD
	and M_店舗.業態CD = M_業態.業態CD

inner join M_地区
	on  M_店舗.企業CD = M_地区.企業CD
	and M_店舗.地区CD = M_地区.地区CD

left join 
(select 企業CD,業態CD,店舗CD,ﾁﾗｼ識別番号,ﾁﾗｼ名称 from M_販促ﾁﾗｼ	where 業態CD=0 and 店舗CD<>0) as M_店舗販促ﾁﾗｼ
	on  A_値割引MF.企業CD = M_店舗販促ﾁﾗｼ.企業CD
	and M_店舗販促ﾁﾗｼ.業態CD = 0
	and A_値割引MF.店舗CD = M_店舗販促ﾁﾗｼ.店舗CD
	and A_値割引MF.ﾁﾗｼ識別番号 = M_店舗販促ﾁﾗｼ.ﾁﾗｼ識別番号

left join 
(select 企業CD,業態CD,店舗CD,ﾁﾗｼ識別番号,ﾁﾗｼ名称 from M_販促ﾁﾗｼ	where 業態CD<>0 and 店舗CD=0) as M_業態販促ﾁﾗｼ
	on  A_値割引MF.企業CD = M_業態販促ﾁﾗｼ.企業CD
	and M_業態.業態CD = M_業態販促ﾁﾗｼ.業態CD
	and M_業態販促ﾁﾗｼ.店舗CD = 0
	and A_値割引MF.ﾁﾗｼ識別番号 = M_業態販促ﾁﾗｼ.ﾁﾗｼ識別番号

left join 
(select 企業CD,業態CD,店舗CD,ﾁﾗｼ識別番号,ﾁﾗｼ名称 from M_販促ﾁﾗｼ	where 業態CD=0 and 店舗CD=0) as M_企業販促ﾁﾗｼ
	on  A_値割引MF.企業CD = M_企業販促ﾁﾗｼ.企業CD
	and M_企業販促ﾁﾗｼ.業態CD = 0
	and M_企業販促ﾁﾗｼ.店舗CD = 0
	and A_値割引MF.ﾁﾗｼ識別番号 = M_企業販促ﾁﾗｼ.ﾁﾗｼ識別番号

left join A_宅配売上伝票HF
	on  A_値割引MF.企業CD = A_宅配売上伝票HF.企業CD
	and A_値割引MF.店舗CD = A_宅配売上伝票HF.店舗CD
	and A_値割引MF.売上日 = A_宅配売上伝票HF.売上日
	and A_値割引MF.売上伝票番号 = A_宅配売上伝票HF.売上伝票番号

left join M_店舗住所
	on  A_宅配売上伝票HF.企業CD = M_店舗住所.企業CD
	and A_宅配売上伝票HF.店舗CD = M_店舗住所.店舗CD
	and A_宅配売上伝票HF.地域CD = M_店舗住所.地域CD
	
where A_宅配売上伝票HF.取消ﾌﾗｸﾞ=0
	
GO



 