SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_仕入先ｶﾚﾝﾀﾞ更新
GO


CREATE  TRIGGER TR_仕入先ｶﾚﾝﾀﾞ更新
ON     M_仕入先ｶﾚﾝﾀﾞ
FOR UPDATE,DELETE
AS
/************************************************************************
 *  オブジェクト: [TR_仕入先ｶﾚﾝﾀﾞ更新]
 *  機能概要    : M_仕入先ｶﾚﾝﾀﾞ変更時の履歴保持対応
 *  備考        : 
 *  更新履歴    : 2007/04/13   新規作成 by 山村
 *              : Rev 24.9.2   V2A9-1115_配送確認カレンダーが検索できない件の対応 by 松本
 ************************************************************************/

    /* DELETEDテーブルからデータ取得 */
    INSERT INTO M_履歴_仕入先ｶﾚﾝﾀﾞ
        (仕入先CD,営業所CD,店舗CD,日付,休日区分,企業CD,配送ﾊﾟﾀｰﾝCD,発注日,納品日,ﾕｰｻﾞID,更新日付)
    SELECT 仕入先CD,営業所CD,店舗CD,日付,休日区分,企業CD,配送ﾊﾟﾀｰﾝCD,発注日,納品日,ﾕｰｻﾞID,更新日付
    FROM DELETED
    /* システム日付の3年前の01/01以降のみ */
    WHERE 日付 >= DATEFROMPARTS(year(DATEADD(year, -3, GETDATE())), 1, 1)


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
