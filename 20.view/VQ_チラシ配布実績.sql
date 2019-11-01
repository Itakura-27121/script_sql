--*************************************************************
--****** オブジェクト : View [VQ_チラシ配布実績]
--****** 更新履歴 　　: Rev 8.6.10 2008/06/10 新規作成 By 大庭
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VQ_チラシ配布実績') and sysstat & 0xf = 2)
	drop view VQ_チラシ配布実績
GO

CREATE VIEW VQ_チラシ配布実績

AS
select
	Q_販促実績F.企業CD,
	M_企業.企業名称,
	M_業態.業態CD,
	M_業態.業態名称,
	M_地区.地区CD,
	M_地区.地区名称,
	Q_販促実績F.店舗CD,
	M_店舗.店舗名称,
	Q_販促実績F.年月日 as 売上日,
	M_店舗住所.ｴﾘｱCD,
	M_ｴﾘｱ.ｴﾘｱ名称,
	M_店舗住所.地域CD,
	M_店舗住所.地域名称,
	M_店舗住所.郵便番号,
	M_店舗住所.都道府県名 as 都道府県,
	M_店舗住所.市区町村名 as 市区町村,
	M_店舗住所.町域名 as 町域,
	Q_販促実績F.配布方法区分,
	M_ﾁﾗｼ配布方法.配布方法,
	Q_販促実績F.ﾁﾗｼ識別CD,
	isnull(isnull(M_店舗販促ﾁﾗｼ.ﾁﾗｼ名称,M_業態販促ﾁﾗｼ.ﾁﾗｼ名称),M_企業販促ﾁﾗｼ.ﾁﾗｼ名称) as ﾁﾗｼ名称,
	Q_販促実績F.配布開始時刻,
	Q_販促実績F.配布終了時刻,
	Q_販促実績F.配布部数,
	Q_販促実績F.配布担当者CD,
	isnull(M_社員.氏名,'') as 配布担当者氏名,
	Q_販促実績F.配布業者名称
from Q_販促実績F

inner join M_企業 
	on  Q_販促実績F.企業CD = M_企業.企業CD 
inner join M_店舗 
	on  Q_販促実績F.企業CD = M_店舗.企業CD 
	and Q_販促実績F.店舗CD = M_店舗.店舗CD
inner join M_業態 
	on  M_店舗.企業CD = M_業態.企業CD
	and M_店舗.業態CD = M_業態.業態CD
inner join  M_地区
	on  M_店舗.企業CD = M_地区.企業CD
	and M_店舗.地区CD = M_地区.地区CD
left join M_店舗住所
	on  Q_販促実績F.企業CD = M_店舗住所.企業CD 
	and Q_販促実績F.店舗CD = M_店舗住所.店舗CD
	and Q_販促実績F.地域CD = M_店舗住所.地域CD
left join M_ｴﾘｱ
	on  Q_販促実績F.企業CD = M_ｴﾘｱ.企業CD 
	and Q_販促実績F.店舗CD = M_ｴﾘｱ.店舗CD
	and M_店舗住所.ｴﾘｱCD = M_ｴﾘｱ.ｴﾘｱCD
left join M_ﾁﾗｼ配布方法
	on  Q_販促実績F.企業CD = M_ﾁﾗｼ配布方法.企業CD 
	and Q_販促実績F.配布方法区分 = M_ﾁﾗｼ配布方法.配布方法区分
left join M_社員
	on  Q_販促実績F.企業CD = M_社員.企業CD 
	and Q_販促実績F.配布担当者CD = M_社員.社員CD
left join M_販促ﾁﾗｼ as M_店舗販促ﾁﾗｼ
	on  Q_販促実績F.企業CD = M_店舗販促ﾁﾗｼ.企業CD 
	and Q_販促実績F.店舗CD = M_店舗販促ﾁﾗｼ.店舗CD
	and Q_販促実績F.ﾁﾗｼ識別CD = M_店舗販促ﾁﾗｼ.ﾁﾗｼ識別番号
	and M_店舗販促ﾁﾗｼ.業態CD=0
left join M_販促ﾁﾗｼ as M_業態販促ﾁﾗｼ
	on  Q_販促実績F.企業CD = M_業態販促ﾁﾗｼ.企業CD 
	and M_業態.業態CD = M_業態販促ﾁﾗｼ.業態CD
	and Q_販促実績F.ﾁﾗｼ識別CD = M_業態販促ﾁﾗｼ.ﾁﾗｼ識別番号
	and M_業態販促ﾁﾗｼ.店舗CD=0
left join M_販促ﾁﾗｼ as M_企業販促ﾁﾗｼ
	on  Q_販促実績F.企業CD = M_企業販促ﾁﾗｼ.企業CD
	and Q_販促実績F.ﾁﾗｼ識別CD = M_企業販促ﾁﾗｼ.ﾁﾗｼ識別番号
	and M_企業販促ﾁﾗｼ.業態CD=0	
	and M_企業販促ﾁﾗｼ.店舗CD=0
where Q_販促実績F.削除日付=''
	


GO



 


 