SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PH_ﾒﾆｭｰ別発注入力食材訂正
GO

CREATE             PROCEDURE PH_ﾒﾆｭｰ別発注入力食材訂正
			@apintKigyoCd			NUMERIC(8,0), 						--企業CD
			@apintTenpoCd			NUMERIC(4,0),						--店舗CD
			@apstrNouhinbi			VARCHAR(10)						--納品日(売上日)
AS

/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名		: PH_ﾒﾆｭｰ別発注入力食材訂正
//  版数		: 001
//  機能概要		: PH_ﾒﾆｭｰ別発注入力食材訂正データの取得
//  引数		: 
//  戻り値		:
//  備考		:
//  更新履歴　	: 2001/03/15 Ver 001 by 志藤
//  更新履歴　	: 2003/06/25 Rev 3.6.25 by 山村 H_ﾒﾆｭｰ予測計算Fから使用数量を取得
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET @apstrNouhinbi = REPLACE(@apstrNouhinbi,'/','')

/* VM_企業店舗食材からの抽出を行う */
	
	SELECT
		H_ﾒﾆｭｰ予測訂正F.企業食材CD,VM_企業店舗食材.企業食材名称,
		"規格" =
		CASE
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrNouhinbi THEN VM_企業店舗食材.規格
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrNouhinbi THEN VM_企業店舗食材.新規格
		END,
		H_ﾒﾆｭｰ予測訂正F.訂正数量,
		"単位名称" = 
		CASE
			WHEN VM_企業店舗食材.配送部門CD<>0 THEN 本部単位.単位名称 ELSE M_単位.単位名称 
		END,
		"新単価開始日" =
		CASE
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrNouhinbi THEN VM_企業店舗食材.新単価開始日
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrNouhinbi THEN VM_企業店舗食材.新新単価開始日
		END,
		"店舗旧仕入単価"	=
		CASE
			WHEN VM_企業店舗食材.配送部門CD<>0 THEN VM_企業店舗食材.振替単価
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrNouhinbi THEN VM_企業店舗食材.店舗旧売価
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrNouhinbi THEN VM_企業店舗食材.新店舗旧売価
		END,
		"店舗新仕入単価"	=
		CASE
			WHEN VM_企業店舗食材.配送部門CD<>0 THEN VM_企業店舗食材.振替単価
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrNouhinbi THEN VM_企業店舗食材.店舗新売価
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrNouhinbi THEN VM_企業店舗食材.新店舗新売価
		END,
		VM_企業店舗食材.大分類CD,VM_企業店舗食材.中分類CD,
		"仕入先CD"	=
		CASE
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrNouhinbi THEN VM_企業店舗食材.仕入先CD
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrNouhinbi THEN VM_企業店舗食材.新仕入先CD
		END,
		予測計算F.使用数量
	FROM 
		(H_ﾒﾆｭｰ予測訂正F INNER JOIN VM_企業店舗食材 ON H_ﾒﾆｭｰ予測訂正F.企業CD = VM_企業店舗食材.企業CD
		AND H_ﾒﾆｭｰ予測訂正F.店舗CD = VM_企業店舗食材.店舗CD AND H_ﾒﾆｭｰ予測訂正F.企業食材CD = VM_企業店舗食材.企業食材CD)
		LEFT JOIN (SELECT 企業CD,店舗CD,納品日,企業食材CD,SUM(使用数量) 使用数量 FROM H_ﾒﾆｭｰ予測計算F 
				   GROUP BY 企業CD,店舗CD,納品日,企業食材CD) 予測計算F
			ON   H_ﾒﾆｭｰ予測訂正F.企業CD=予測計算F.企業CD
			AND H_ﾒﾆｭｰ予測訂正F.店舗CD=予測計算F.店舗CD
			AND H_ﾒﾆｭｰ予測訂正F.納品日=予測計算F.納品日
			AND H_ﾒﾆｭｰ予測訂正F.企業食材CD=予測計算F.企業食材CD

		LEFT JOIN M_単位 ON
		(CASE
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') > @apstrNouhinbi THEN VM_企業店舗食材.単価単位
			WHEN REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') IS NULL OR  
			     REPLACE(VM_企業店舗食材.新仕入先開始日,'/','') <= @apstrNouhinbi THEN VM_企業店舗食材.新単価単位
			ELSE 0
		END) = M_単位.単位CD
		LEFT JOIN M_単位 本部単位 ON VM_企業店舗食材.本部在庫単位 = 本部単位.単位CD
	WHERE
		H_ﾒﾆｭｰ予測訂正F.企業CD = @apintKigyoCd AND H_ﾒﾆｭｰ予測訂正F.店舗CD = @apintTenpoCd AND
		REPLACE(H_ﾒﾆｭｰ予測訂正F.納品日,'/','') = @apstrNouhinbi
	ORDER BY VM_企業店舗食材.大分類CD, VM_企業店舗食材.中分類CD, VM_企業店舗食材.企業食材CD





GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

