
--*************************************************************
--****** オブジェクト : ビュー [VJ_買掛締]
--****** 更新履歴 　　: 2010/10/13 新規作成 Yamamura.
--*************************************************************
if exists (select * from sysobjects where id = object_id('VJ_買掛締') and sysstat & 0xf = 2)
	drop view VJ_買掛締
GO

CREATE VIEW VJ_買掛締

AS

SELECT 
	企業CD,
	仕入先CD,
	買掛締年月日 
FROM S_買掛締F 

UNION

SELECT 
	企業CD,
	仕入先CD,
	買掛締年月日 
FROM S_買掛仮締F 
