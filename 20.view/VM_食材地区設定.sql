--*************************************************************
--****** オブジェクト : ビュー [toho].[VM_食材地区設定]
--****** 更新履歴 　　: 2001/05/22 新規作成 yamamura.
--******          　　: 2017/11/21 【保守対応】他企業の地区名が表示される不具合修正 by 末永
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VM_食材地区設定') and sysstat & 0xf = 2)
	drop view VM_食材地区設定
GO

CREATE VIEW VM_食材地区設定

AS

SELECT 
	M_食材地区単価.企業CD,
	M_食材地区単価.企業食材CD,
	M_食材地区単価.地区CD,
	M_地区.地区名称,
	M_食材地区単価.新仕入先開始日,
	"旧業者CD" = M_旧食材.業者CD,
	"旧業者略称" = M_旧業者.仕入先略称,
	"旧業者食材CD" = M_旧食材.業者食材CD,
	"新業者CD" = M_新食材.業者CD,
	"新業者略称" = M_新業者.仕入先略称,
	"新業者食材CD" = M_新食材.業者食材CD,
	M_食材地区単価.更新日付
FROM M_食材地区単価 WITH(NOLOCK)
LEFT JOIN M_業者企業食材 AS M_旧食材 WITH(NOLOCK)
	ON	M_食材地区単価.旧食材ID=M_旧食材.食材ID
LEFT JOIN M_仕入先 AS M_旧業者 WITH(NOLOCK)
	ON M_旧食材.業者CD=M_旧業者.仕入先CD
LEFT JOIN M_業者企業食材 AS M_新食材 WITH(NOLOCK)
	ON M_食材地区単価.新食材ID=M_新食材.食材ID
LEFT JOIN M_仕入先 AS M_新業者 WITH(NOLOCK)
	ON M_新食材.業者CD=M_新業者.仕入先CD
LEFT JOIN M_地区 WITH(NOLOCK)
	ON  M_地区.企業CD=M_食材地区単価.企業CD
	AND M_地区.地区CD=M_食材地区単価.地区CD

GO
