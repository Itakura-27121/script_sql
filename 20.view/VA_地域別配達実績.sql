--*************************************************************
--****** オブジェクト : View [VA_地域別配達実績]
--****** 更新履歴 　　: 2008/01/16 新規作成 By 大庭
--****** 更新履歴 　　: 2008/06/11 項目[顧客CD]追加 By 大庭
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VA_地域別配達実績') and sysstat & 0xf = 2)
	drop view VA_地域別配達実績
GO

CREATE VIEW VA_地域別配達実績

AS

select
	A_配達実績F.企業CD,
	M_企業.企業名称,
	M_業態.業態CD,
	M_業態.業態名称,
	M_地区.地区CD,
	M_地区.地区名称,
	A_配達実績F.店舗CD,
	M_店舗.店舗名称,
	A_配達実績F.売上日,
	A_配達実績F.売上伝票番号,
	A_配達実績F.配達担当者CD,
	A_配達実績F.受付日時,
	A_配達実績F.出店時刻,
	A_配達実績F.配達予測時刻,
	A_配達実績F.帰店時刻,
	A_配達実績F.出店待時間,
	A_配達実績F.配達所要時間,
	A_配達実績F.ｽﾃｰﾀｽ,
	A_配達実績F.精算時刻,
	A_配達実績F.同時配達区分,
	A_配達実績F.同時配達伝票,
	A_配達実績F.遅配区分,
	A_配達実績F.自動帰店区分,
	A_配達実績F.備考,
	A_宅配売上伝票HF.顧客CD,
	M_店舗住所.ｴﾘｱCD,
	M_ｴﾘｱ.ｴﾘｱ名称,
	M_店舗住所.地域CD,
	M_店舗住所.地域名称,
	M_店舗住所.郵便番号,
	M_店舗住所.都道府県名 as 都道府県,
	M_店舗住所.市区町村名 as 市区町村,
	M_店舗住所.町域名 as 町域 

from A_配達実績F

inner join M_企業 
	on  A_配達実績F.企業CD = M_企業.企業CD 
inner join M_店舗 
	on  A_配達実績F.企業CD = M_店舗.企業CD 
	and A_配達実績F.店舗CD = M_店舗.店舗CD
inner join M_業態 
	on  M_店舗.企業CD = M_業態.企業CD
	and M_店舗.業態CD = M_業態.業態CD
inner join  M_地区
	on  M_店舗.企業CD = M_地区.企業CD
	and M_店舗.地区CD = M_地区.地区CD
left join A_宅配売上伝票HF
	on  A_配達実績F.企業CD = A_宅配売上伝票HF.企業CD 
	and A_配達実績F.店舗CD = A_宅配売上伝票HF.店舗CD
	and A_配達実績F.売上伝票番号 = A_宅配売上伝票HF.売上伝票番号

left join M_店舗住所
	on  A_配達実績F.企業CD = M_店舗住所.企業CD 
	and A_配達実績F.店舗CD = M_店舗住所.店舗CD
	and A_宅配売上伝票HF.地域CD = M_店舗住所.地域CD
left join M_ｴﾘｱ
	on  A_配達実績F.企業CD = M_ｴﾘｱ.企業CD 
	and A_配達実績F.店舗CD = M_ｴﾘｱ.店舗CD
	and M_店舗住所.ｴﾘｱCD = M_ｴﾘｱ.ｴﾘｱCD


GO



 


 