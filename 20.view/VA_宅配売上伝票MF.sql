/************************************************************************
 *  オブジェクト: [VA_宅配売上伝票MF]
 *  備考        : Rev 16.1.15 の調査内容は、\\AspitFSN1\share\Document\20.保守\20.調査資料\20160112 売上実績DLレスポンス対応 に保存
 *              : 
 *  更新履歴    : Rev 8.4.1    新規作成 By 大庭
 *              : Rev 9.7.9    [取消ﾌﾗｸﾞ]追加、取消ﾌﾗｸﾞ=1を除く By 大庭
 *              : Rev 14.6.24  [原価]追加 By 酒匂
 *              : Rev 16.1.15  A_日別ﾒﾆｭｰF インデックス指定 by tamura
 *              : Rev 19.7.23  No.18_055 宅配システム軽減税率対応(s-888) by 末永
 ************************************************************************/
if exists (select * from sysobjects where id = object_id('VA_宅配売上伝票MF') and sysstat & 0xf = 2)
	drop view VA_宅配売上伝票MF
GO


CREATE VIEW VA_宅配売上伝票MF

AS

select 
	A_宅配売上伝票MF.企業CD,
	M_企業.企業名称,
	M_業態.業態CD,
	M_業態.業態名称,
	M_地区.地区CD,
	M_地区.地区名称,
	A_宅配売上伝票MF.店舗CD,
	M_店舗.店舗名称,
	A_宅配売上伝票MF.売上伝票番号,
	A_宅配売上伝票MF.売上日,
	A_宅配売上伝票MF.行番号,
	A_宅配売上伝票MF.ｻﾌﾞ行番号,
	A_宅配売上伝票MF.ｾｯﾄ区分,
	A_宅配売上伝票MF.明細区分,
	A_宅配売上伝票MF.ﾁﾗｼ識別番号,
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
	A_宅配売上伝票MF.売価,
	ISNULL(A_日別ﾒﾆｭｰF.原価,0) AS 原価,
	A_宅配売上伝票MF.値引後売価,
	A_宅配売上伝票MF.値割引CD,
	A_宅配売上伝票MF.値割引割合,
	A_宅配売上伝票MF.数量,
	A_宅配売上伝票MF.売価金額,
	ROUND(ISNULL(A_日別ﾒﾆｭｰF.原価,0) * A_宅配売上伝票MF.数量 +0.5,0,1)  AS 原価金額,
	A_宅配売上伝票MF.消費税区分,
	A_宅配売上伝票MF.内税消費税,
	A_宅配売上伝票MF.ﾕｰｻﾞID,
	A_宅配売上伝票HF.取消ﾌﾗｸﾞ,
	A_宅配売上伝票MF.店舗CD AS ASPIT店舗CD,
	A_宅配売上伝票MF.消費税率区分

from A_宅配売上伝票MF

inner join M_企業
	on  A_宅配売上伝票MF.企業CD = M_企業.企業CD

inner join M_店舗
	on  A_宅配売上伝票MF.企業CD = M_店舗.企業CD
	and A_宅配売上伝票MF.店舗CD = M_店舗.店舗CD

inner join M_業態
	on  M_店舗.企業CD = M_業態.企業CD
	and M_店舗.業態CD = M_業態.業態CD

inner join M_地区
	on  M_店舗.企業CD = M_地区.企業CD
	and M_店舗.地区CD = M_地区.地区CD

left join 
(select 企業CD,業態CD,店舗CD,ﾁﾗｼ識別番号,ﾁﾗｼ名称 from M_販促ﾁﾗｼ	where 業態CD=0 and 店舗CD<>0) as M_店舗販促ﾁﾗｼ
	on  A_宅配売上伝票MF.企業CD = M_店舗販促ﾁﾗｼ.企業CD
	and M_店舗販促ﾁﾗｼ.業態CD = 0
	and A_宅配売上伝票MF.店舗CD = M_店舗販促ﾁﾗｼ.店舗CD
	and A_宅配売上伝票MF.ﾁﾗｼ識別番号 = M_店舗販促ﾁﾗｼ.ﾁﾗｼ識別番号

left join 
(select 企業CD,業態CD,店舗CD,ﾁﾗｼ識別番号,ﾁﾗｼ名称 from M_販促ﾁﾗｼ	where 業態CD<>0 and 店舗CD=0) as M_業態販促ﾁﾗｼ
	on  A_宅配売上伝票MF.企業CD = M_業態販促ﾁﾗｼ.企業CD
	and M_業態.業態CD = M_業態販促ﾁﾗｼ.業態CD
	and M_業態販促ﾁﾗｼ.店舗CD = 0
	and A_宅配売上伝票MF.ﾁﾗｼ識別番号 = M_業態販促ﾁﾗｼ.ﾁﾗｼ識別番号

left join 
(select 企業CD,業態CD,店舗CD,ﾁﾗｼ識別番号,ﾁﾗｼ名称 from M_販促ﾁﾗｼ	where 業態CD=0 and 店舗CD=0) as M_企業販促ﾁﾗｼ
	on  A_宅配売上伝票MF.企業CD = M_企業販促ﾁﾗｼ.企業CD
	and M_企業販促ﾁﾗｼ.業態CD = 0
	and M_企業販促ﾁﾗｼ.店舗CD = 0
	and A_宅配売上伝票MF.ﾁﾗｼ識別番号 = M_企業販促ﾁﾗｼ.ﾁﾗｼ識別番号

inner join A_宅配売上伝票HF
	on  A_宅配売上伝票MF.企業CD = A_宅配売上伝票HF.企業CD
	and A_宅配売上伝票MF.店舗CD = A_宅配売上伝票HF.店舗CD
	and A_宅配売上伝票MF.売上日 = A_宅配売上伝票HF.売上日
	and A_宅配売上伝票MF.売上伝票番号 = A_宅配売上伝票HF.売上伝票番号
	
Left Join M_ﾒﾆｭｰ構成区分 AS M_ﾒﾆｭｰ構成区分1
  on  A_宅配売上伝票MF.企業CD=M_ﾒﾆｭｰ構成区分1.企業CD
  and M_店舗.業態CD=M_ﾒﾆｭｰ構成区分1.業態CD
  and A_宅配売上伝票MF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD=M_ﾒﾆｭｰ構成区分1.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
  and M_ﾒﾆｭｰ構成区分1.構成区分=1
  
Left Join M_ﾒﾆｭｰ構成区分 AS M_ﾒﾆｭｰ構成区分2
  on  A_宅配売上伝票MF.企業CD=M_ﾒﾆｭｰ構成区分2.企業CD
  and M_店舗.業態CD=M_ﾒﾆｭｰ構成区分2.業態CD
  and A_宅配売上伝票MF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD=M_ﾒﾆｭｰ構成区分2.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD 
  and M_ﾒﾆｭｰ構成区分2.構成区分=2
  
left join 
(select 企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,原価 
from A_日別ﾒﾆｭｰF with(index (IDX_A_日別ﾒﾆｭｰF2))
group by 企業CD,店舗CD,売上日,ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,ﾒﾆｭｰ部門CD,ﾒﾆｭｰCD,原価
) A_日別ﾒﾆｭｰF	
	on  A_宅配売上伝票MF.企業CD = A_日別ﾒﾆｭｰF.企業CD
	and A_宅配売上伝票MF.店舗CD = A_日別ﾒﾆｭｰF.店舗CD
	and A_宅配売上伝票MF.売上日 = A_日別ﾒﾆｭｰF.売上日
	and A_宅配売上伝票MF.ﾒﾆｭｰ部門CD = A_日別ﾒﾆｭｰF.ﾒﾆｭｰ部門CD
	and A_宅配売上伝票MF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD = A_日別ﾒﾆｭｰF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD
	and CONVERT(VARCHAR,A_宅配売上伝票MF.商品CD)
	    + CASE WHEN 
	    	(CASE WHEN ((M_ﾒﾆｭｰ構成区分1.ﾒﾆｭｰCD桁=2) or (M_ﾒﾆｭｰ構成区分2.ﾒﾆｭｰCD桁=1)) THEN  A_宅配売上伝票MF.設定CD1 ELSE A_宅配売上伝票MF.設定CD2 END) = 0 
	    THEN '' ELSE ISNULL(CONVERT(VARCHAR,(CASE WHEN ((M_ﾒﾆｭｰ構成区分1.ﾒﾆｭｰCD桁=2) or (M_ﾒﾆｭｰ構成区分2.ﾒﾆｭｰCD桁=1)) THEN  A_宅配売上伝票MF.設定CD1 ELSE A_宅配売上伝票MF.設定CD2 END)),'') END
	    + CASE WHEN 
	    	(CASE WHEN ((M_ﾒﾆｭｰ構成区分1.ﾒﾆｭｰCD桁=2) or (M_ﾒﾆｭｰ構成区分2.ﾒﾆｭｰCD桁=1)) THEN  A_宅配売上伝票MF.設定CD2 ELSE A_宅配売上伝票MF.設定CD1 END) = 0 
	    THEN '' ELSE ISNULL(CONVERT(VARCHAR,(CASE WHEN ((M_ﾒﾆｭｰ構成区分1.ﾒﾆｭｰCD桁=2) or (M_ﾒﾆｭｰ構成区分2.ﾒﾆｭｰCD桁=1)) THEN  A_宅配売上伝票MF.設定CD2 ELSE A_宅配売上伝票MF.設定CD1 END)),'') END
	    = CONVERT(VARCHAR,A_日別ﾒﾆｭｰF.ﾒﾆｭｰCD)	

where A_宅配売上伝票HF.取消ﾌﾗｸﾞ=0



GO



 