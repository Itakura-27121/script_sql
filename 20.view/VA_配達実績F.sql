--*************************************************************
--****** オブジェクト : View [VA_配達実績F]
--****** 更新履歴 　　: 2008/04/01 新規作成 By 大庭
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VA_配達実績F') and sysstat & 0xf = 2)
	drop view VA_配達実績F
GO


CREATE VIEW VA_配達実績F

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
	A_配達実績F.備考

from A_配達実績F

inner join M_企業
	on  A_配達実績F.企業CD = M_企業.企業CD

inner join M_店舗
	on  A_配達実績F.企業CD = M_店舗.企業CD
	and A_配達実績F.店舗CD = M_店舗.店舗CD

inner join M_業態
	on  M_店舗.企業CD = M_業態.企業CD
	and M_店舗.業態CD = M_業態.業態CD

inner join M_地区
	on  M_店舗.企業CD = M_地区.企業CD
	and M_店舗.地区CD = M_地区.地区CD

GO



 