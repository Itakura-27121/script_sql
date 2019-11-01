--*************************************************************
--****** オブジェクト : View [VBZ_品質管理DL]
--****** 更新履歴 　　: 2009/01/27 新規作成 By 大庭
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VBZ_品質管理DL') and sysstat & 0xf = 2)
	drop view VBZ_品質管理DL
GO

CREATE VIEW VBZ_品質管理DL

AS

select
	 BZ_依頼.依頼伝票番号 as 受付番号
	,BZ_依頼.顧客CD as お客様番号
	,BZ_依頼.受付日
	,M_顧客.会社名
	,M_顧客.会社名ｶﾅ
	,M_顧客.郵便番号
	,M_顧客.都道府県 + M_顧客.住所1 + M_顧客.住所2 as 所在地
	,M_顧客.ﾒｰﾙｱﾄﾞﾚｽ
	,M_顧客.TEL
	,M_顧客.FAX
	,M_顧客.担当者名
	,M_顧客.所属
	,M_顧客.役職
	,case when M_顧客.請求先ﾌﾗｸﾞ=1 then '同上' else M_顧客.請求先 end as 請求先
	,case when isnull(BZ_依頼.依頼目的備考,'') = '' 
		then BZ_依頼.依頼目的 else BZ_依頼.依頼目的 + ' ' + BZ_依頼.依頼目的備考 end as 依頼目的
	,BZ_依頼.希望納期日 
	,BZ_依頼.希望納期時間
	,BZ_依頼.結果速報
	,case when isnull(BZ_依頼.検査証発送備考,'') = '' 
		then BZ_依頼.検査証発送 else BZ_依頼.検査証発送 + ' ' + BZ_依頼.検査証発送備考 end as 検査証発送
	,BZ_依頼.検査証発送着日
	,case when isnull(BZ_依頼.検査証発行単位備考,'') = '' 
		then BZ_依頼.検査証発行単位 else BZ_依頼.検査証発行単位 + ' ' + BZ_依頼.検査証発行単位備考 end as 検査証発行単位
	,BZ_依頼.発行部数
	,BZ_商品.商品名
	,BZ_商品.メーカー
	,BZ_商品.備考 as 商品備考
	,BZ_商品.試料状態
	,BZ_商品.試料返却
	,BZ_明細.小分類CD
	,M_小分類.小分類名
	,BZ_商品.要望内容
	,BZ_商品.概算見積
	,BZ_依頼.備考
 	,55 as 企業CD
	,1 as 店舗CD 

from BZ_品質管理依頼 BZ_依頼

left join  M_品質管理顧客 M_顧客
  on  BZ_依頼.顧客CD=M_顧客.顧客CD

left join  BZ_品質管理依頼商品 BZ_商品
  on  BZ_依頼.依頼伝票番号=BZ_商品.依頼伝票番号

left join BZ_品質管理依頼明細 BZ_明細
  on  BZ_商品.依頼伝票番号=BZ_明細.依頼伝票番号
  and BZ_商品.検査ﾌﾗｸﾞ=BZ_明細.検査ﾌﾗｸﾞ
  and BZ_商品.連番=BZ_明細.連番 

left join M_品質管理小分類 M_小分類
  on BZ_明細.小分類CD=M_小分類.小分類CD 

GO