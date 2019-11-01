--*************************************************************
--****** オブジェクト : ビュー [toho].[VS_本部発注]
--****** 更新履歴 　　: 2002/05/17 新規作成 Yamamura.
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_本部発注') and sysstat & 0xf = 2)
	drop view VS_本部発注
GO

CREATE VIEW VS_本部発注

AS

SELECT 
	WK_本部発注.企業CD,
	WK_本部発注.店舗CD, 
	convert(numeric,left('1'+right( '00000000'+convert(varchar,WK_本部発注.本部配送部門CD) ,8),9)) AS 本部配送部門CD,
	M_店舗.店舗名称, 
	WK_本部発注.部門CD, 
	M_部門.部門名称, 
	CASE WHEN H_発注F.納品日 IS NULL THEN G_振替F.納品日 ELSE H_発注F.納品日 END AS 納品日, 
	WK_本部発注.企業食材CD,
	VM_企業店舗食材.企業食材名称,
	CASE
		WHEN SUBSTRING(REPLACE(CONVERT(varchar,GETDATE(),120),'-','/'),1,10) >= VM_企業店舗食材.新仕入先開始日 
		THEN VM_企業店舗食材.新規格 ELSE VM_企業店舗食材.規格
	END
	 AS 規格,		
	CASE WHEN H_発注F.発注数量 IS NULL THEN G_振替F.発注数量 ELSE H_発注F.発注数量 END AS 発注数量, 
	VM_企業店舗食材.本部発注単位,
	M_単位.単位名称 AS 発注単位名称,		 
	VM_企業店舗食材.本部在庫単位,
	M_単位_在庫.単位名称 AS 在庫単位名称,		 
	CASE WHEN G_振替F.振替単価 IS NULL THEN VM_企業店舗食材.振替単価 ELSE G_振替F.振替単価 END AS 振替単価,
	VM_企業店舗食材.本部入数,
	CASE WHEN G_振替F.振替数量 IS NULL THEN 0 ELSE G_振替F.振替数量 END AS 出荷数量,
	CASE WHEN G_振替F.振替金額 IS NULL THEN H_発注F.発注金額 ELSE G_振替F.振替金額 END AS 発注金額,
	CASE WHEN G_振替F.振替金額 IS NULL THEN 0 ELSE 1 END AS 出荷確定ﾌﾗｸﾞ
FROM 
	(select 企業CD,店舗CD,部門CD,本部配送部門CD,発注日,納品日,企業食材CD from H_発注F where 本部配送部門CD<>0
	 union
	 select 企業CD,振替先店舗CD,振替先部門CD,振替元店舗CD,発注日,納品日,企業食材CD From G_振替F	where 発注日 <> '' and not 発注日 is null) WK_本部発注
	LEFT JOIN H_発注F ON H_発注F.企業CD = WK_本部発注.企業CD AND H_発注F.本部配送部門CD = WK_本部発注.本部配送部門CD
			  AND H_発注F.店舗CD = WK_本部発注.店舗CD AND H_発注F.部門CD = WK_本部発注.部門CD
			  AND H_発注F.企業食材CD = WK_本部発注.企業食材CD AND H_発注F.発注日 = WK_本部発注.発注日
	LEFT JOIN M_店舗 ON WK_本部発注.企業CD = M_店舗.企業CD AND WK_本部発注.本部配送部門CD = M_店舗.店舗CD
	LEFT JOIN M_部門 ON WK_本部発注.企業CD = M_部門.企業CD AND WK_本部発注.店舗CD = M_部門.店舗CD AND WK_本部発注.部門CD = M_部門.部門CD 
      LEFT JOIN VM_企業店舗食材 ON WK_本部発注.企業CD =VM_企業店舗食材.企業CD and WK_本部発注.店舗CD =VM_企業店舗食材.店舗CD and WK_本部発注.企業食材CD =VM_企業店舗食材.企業食材CD
	LEFT JOIN M_単位 ON VM_企業店舗食材.本部発注単位 = M_単位.単位CD
	LEFT JOIN M_単位 AS M_単位_在庫 ON VM_企業店舗食材.本部在庫単位 = M_単位_在庫.単位CD
	LEFT JOIN G_振替F ON G_振替F.企業CD = WK_本部発注.企業CD AND G_振替F.振替元店舗CD = WK_本部発注.本部配送部門CD
			  AND G_振替F.振替先店舗CD = WK_本部発注.店舗CD AND G_振替F.振替先部門CD = WK_本部発注.部門CD
			  AND G_振替F.企業食材CD = WK_本部発注.企業食材CD AND G_振替F.発注日 = WK_本部発注.発注日
WHERE WK_本部発注.本部配送部門CD<>0

GO
