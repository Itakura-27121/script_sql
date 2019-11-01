--*************************************************************
--****** オブジェクト : View [VA_宅配売上伝票_値割引実績MF_修正削除]
--****** 更新履歴 　　: 2009/07/09 新規作成 By 大庭
--******          　　: Rev 19.7.23  No.18_055 宅配システム軽減税率対応(s-888) by 末永
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VA_宅配売上伝票_値割引実績MF_修正削除') and sysstat & 0xf = 2)
	drop view VA_宅配売上伝票_値割引実績MF_修正削除
GO


CREATE VIEW VA_宅配売上伝票_値割引実績MF_修正削除

AS
select 
	WK_宅配伝票.修正日時, 
	WK_宅配伝票.企業CD,
	M_企業.企業名称,
	M_業態.業態CD,
	M_業態.業態名称,
	M_地区.地区CD,
	M_地区.地区名称,
	WK_宅配伝票.店舗CD,
	M_店舗.店舗名称,
	A_宅配売上伝票HF.顧客CD,
	A_宅配売上伝票HF.地域CD,
	M_店舗住所.地域名称,
	WK_宅配伝票.売上伝票番号,
	WK_宅配伝票.売上日,
	WK_宅配伝票.行番号,
	WK_宅配伝票.ｻﾌﾞ行番号,
	WK_宅配伝票.押下順,
	WK_宅配伝票.ｸｰﾎﾟﾝ番号,
	WK_宅配伝票.ｸｰﾎﾟﾝ名称,
	WK_宅配伝票.ｸｰﾎﾟﾝ対象,
	WK_宅配伝票.ﾁﾗｼ識別番号,
	isnull(M_店舗販促ﾁﾗｼ.ﾁﾗｼ名称, isnull(M_業態販促ﾁﾗｼ.ﾁﾗｼ名称, M_企業販促ﾁﾗｼ.ﾁﾗｼ名称)) as ﾁﾗｼ名称,
	WK_宅配伝票.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
	WK_宅配伝票.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
	WK_宅配伝票.ﾒﾆｭｰ部門CD,
	WK_宅配伝票.ﾒﾆｭｰ部門名称,
	WK_宅配伝票.商品CD,
	WK_宅配伝票.商品名称,
	WK_宅配伝票.設定CD1,
	WK_宅配伝票.設定名称1,
	WK_宅配伝票.設定CD2,
	WK_宅配伝票.設定名称2,
	WK_宅配伝票.設定CD3,
	WK_宅配伝票.ﾄｯﾋﾟﾝｸﾞﾌﾗｸﾞ,
	WK_宅配伝票.値割引金額,
	WK_宅配伝票.値割引区分,
	WK_宅配伝票.値割引割合,
	WK_宅配伝票.ﾕｰｻﾞID,
	WK_宅配伝票.取消ﾌﾗｸﾞ,
	WK_宅配伝票.店舗CD AS ASPIT店舗CD
	
from (

 		--修正伝票に対する正規伝票
		select 
			'' as 修正日時, 
			A_値割引MF.企業CD,
			A_値割引MF.店舗CD,
			A_値割引MF.売上伝票番号,
			A_値割引MF.売上日,
			A_値割引MF.行番号,
			A_値割引MF.ｻﾌﾞ行番号,
			A_値割引MF.押下順,
			A_値割引MF.ｸｰﾎﾟﾝ番号,
			A_値割引MF.ｸｰﾎﾟﾝ名称,
			A_値割引MF.ｸｰﾎﾟﾝ対象,
			A_値割引MF.ﾁﾗｼ識別番号,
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
			A_宅配売上伝票HF.取消ﾌﾗｸﾞ
			
		from A_宅配売上伝票_値割引実績MF A_値割引MF
		
		left join A_宅配売上伝票MF 
			on  A_値割引MF.企業CD = A_宅配売上伝票MF.企業CD
			and A_値割引MF.店舗CD = A_宅配売上伝票MF.店舗CD
			and A_値割引MF.売上伝票番号 = A_宅配売上伝票MF.売上伝票番号
			and A_値割引MF.売上日 = A_宅配売上伝票MF.売上日
			and A_値割引MF.行番号 = A_宅配売上伝票MF.行番号
			and A_値割引MF.ｻﾌﾞ行番号 = A_宅配売上伝票MF.ｻﾌﾞ行番号

		left join (select distinct 企業CD,店舗CD,売上伝票番号,売上日,行番号,ｻﾌﾞ行番号 from A_履歴_宅配売上伝票_値割引実績MF) A_履歴_値割引MF
			on  A_宅配売上伝票MF.企業CD = A_履歴_値割引MF.企業CD
			and A_宅配売上伝票MF.店舗CD = A_履歴_値割引MF.店舗CD
			and A_宅配売上伝票MF.売上伝票番号 = A_履歴_値割引MF.売上伝票番号
			and A_宅配売上伝票MF.売上日 = A_履歴_値割引MF.売上日
			and A_宅配売上伝票MF.行番号 = A_履歴_値割引MF.行番号
			and A_宅配売上伝票MF.ｻﾌﾞ行番号 = A_履歴_値割引MF.ｻﾌﾞ行番号
	
		left join A_宅配売上伝票HF
			on  A_宅配売上伝票MF.企業CD = A_宅配売上伝票HF.企業CD
			and A_宅配売上伝票MF.店舗CD = A_宅配売上伝票HF.店舗CD
			and A_宅配売上伝票MF.売上日 = A_宅配売上伝票HF.売上日
			and A_宅配売上伝票MF.売上伝票番号 = A_宅配売上伝票HF.売上伝票番号	
	
		where A_宅配売上伝票HF.取消ﾌﾗｸﾞ=0
		and A_履歴_値割引MF.売上伝票番号 is not null --履歴Fが存在する正規伝票に絞込み
	
		union all

		select 
			A_履歴_値割引MF.修正日時, 
			A_履歴_値割引MF.企業CD,
			A_履歴_値割引MF.店舗CD,
			A_履歴_値割引MF.売上伝票番号,
			A_履歴_値割引MF.売上日,
			A_履歴_値割引MF.行番号,
			A_履歴_値割引MF.ｻﾌﾞ行番号,
			A_履歴_値割引MF.押下順,
			A_履歴_値割引MF.ｸｰﾎﾟﾝ番号,
			A_履歴_値割引MF.ｸｰﾎﾟﾝ名称,
			A_履歴_値割引MF.ｸｰﾎﾟﾝ対象,
			A_履歴_値割引MF.ﾁﾗｼ識別番号,
			A_履歴MF.ﾒﾆｭｰｸﾞﾙｰﾌﾟCD,
			A_履歴MF.ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称,
			A_履歴MF.ﾒﾆｭｰ部門CD,
			A_履歴MF.ﾒﾆｭｰ部門名称,
			A_履歴MF.商品CD,
			A_履歴MF.商品名称,
			A_履歴MF.設定CD1,
			A_履歴MF.設定名称1,
			A_履歴MF.設定CD2,
			A_履歴MF.設定名称2,
			A_履歴MF.設定CD3,
			A_履歴MF.ﾄｯﾋﾟﾝｸﾞﾌﾗｸﾞ,
			A_履歴_値割引MF.値割引金額,
			A_履歴_値割引MF.値割引区分,
			A_履歴_値割引MF.値割引割合,
			A_履歴_値割引MF.ﾕｰｻﾞID,
			case when A_取消伝票HF.売上伝票番号 is NULL then 2 else 1 end 取消ﾌﾗｸﾞ
			
		from A_履歴_宅配売上伝票_値割引実績MF A_履歴_値割引MF
		
		left join A_履歴_宅配売上伝票MF A_履歴MF
			on  A_履歴_値割引MF.企業CD = A_履歴MF.企業CD
			and A_履歴_値割引MF.店舗CD = A_履歴MF.店舗CD
			and A_履歴_値割引MF.売上伝票番号 = A_履歴MF.売上伝票番号
			and A_履歴_値割引MF.売上日 = A_履歴MF.売上日
			and A_履歴_値割引MF.行番号 = A_履歴MF.行番号
			and A_履歴_値割引MF.ｻﾌﾞ行番号 = A_履歴MF.ｻﾌﾞ行番号
			and A_履歴_値割引MF.修正日時 = A_履歴MF.修正日時

		left join A_履歴_宅配売上伝票HF A_履歴HF
			on  A_履歴MF.企業CD = A_履歴HF.企業CD
			and A_履歴MF.店舗CD = A_履歴HF.店舗CD
			and A_履歴MF.売上伝票番号 = A_履歴HF.売上伝票番号	
			and A_履歴MF.修正日時 = A_履歴HF.修正日時
	
		left join (select distinct 企業CD,店舗CD,売上伝票番号,修正回数 from A_宅配売上伝票HF where 取消ﾌﾗｸﾞ=1) A_取消伝票HF
			on  A_履歴HF.企業CD = A_取消伝票HF.企業CD
			and A_履歴HF.店舗CD = A_取消伝票HF.店舗CD
			and A_履歴HF.売上伝票番号 = A_取消伝票HF.売上伝票番号
			and A_履歴HF.修正回数 = A_取消伝票HF.修正回数-1  --履歴Fの最後の伝票(修正回数が1個前の伝票)とJOIN
			
) WK_宅配伝票

inner join M_企業
	on  WK_宅配伝票.企業CD = M_企業.企業CD

inner join M_店舗
	on  WK_宅配伝票.企業CD = M_店舗.企業CD
	and WK_宅配伝票.店舗CD = M_店舗.店舗CD

inner join M_業態
	on  M_店舗.企業CD = M_業態.企業CD
	and M_店舗.業態CD = M_業態.業態CD

inner join M_地区
	on  M_店舗.企業CD = M_地区.企業CD
	and M_店舗.地区CD = M_地区.地区CD

left join 
(select 企業CD,業態CD,店舗CD,ﾁﾗｼ識別番号,ﾁﾗｼ名称 from M_販促ﾁﾗｼ	where 業態CD=0 and 店舗CD<>0) as M_店舗販促ﾁﾗｼ
	on  WK_宅配伝票.企業CD = M_店舗販促ﾁﾗｼ.企業CD
	and M_店舗販促ﾁﾗｼ.業態CD = 0
	and WK_宅配伝票.店舗CD = M_店舗販促ﾁﾗｼ.店舗CD
	and WK_宅配伝票.ﾁﾗｼ識別番号 = M_店舗販促ﾁﾗｼ.ﾁﾗｼ識別番号

left join 
(select 企業CD,業態CD,店舗CD,ﾁﾗｼ識別番号,ﾁﾗｼ名称 from M_販促ﾁﾗｼ	where 業態CD<>0 and 店舗CD=0) as M_業態販促ﾁﾗｼ
	on  WK_宅配伝票.企業CD = M_業態販促ﾁﾗｼ.企業CD
	and M_業態.業態CD = M_業態販促ﾁﾗｼ.業態CD
	and M_業態販促ﾁﾗｼ.店舗CD = 0
	and WK_宅配伝票.ﾁﾗｼ識別番号 = M_業態販促ﾁﾗｼ.ﾁﾗｼ識別番号

left join 
(select 企業CD,業態CD,店舗CD,ﾁﾗｼ識別番号,ﾁﾗｼ名称 from M_販促ﾁﾗｼ	where 業態CD=0 and 店舗CD=0) as M_企業販促ﾁﾗｼ
	on  WK_宅配伝票.企業CD = M_企業販促ﾁﾗｼ.企業CD
	and M_企業販促ﾁﾗｼ.業態CD = 0
	and M_企業販促ﾁﾗｼ.店舗CD = 0
	and WK_宅配伝票.ﾁﾗｼ識別番号 = M_企業販促ﾁﾗｼ.ﾁﾗｼ識別番号

inner join A_宅配売上伝票HF
	on  WK_宅配伝票.企業CD = A_宅配売上伝票HF.企業CD
	and WK_宅配伝票.店舗CD = A_宅配売上伝票HF.店舗CD
	and WK_宅配伝票.売上日 = A_宅配売上伝票HF.売上日
	and WK_宅配伝票.売上伝票番号 = A_宅配売上伝票HF.売上伝票番号

left join M_店舗住所
	on  A_宅配売上伝票HF.企業CD = M_店舗住所.企業CD
	and A_宅配売上伝票HF.店舗CD = M_店舗住所.店舗CD
	and A_宅配売上伝票HF.地域CD = M_店舗住所.地域CD
	

GO



 