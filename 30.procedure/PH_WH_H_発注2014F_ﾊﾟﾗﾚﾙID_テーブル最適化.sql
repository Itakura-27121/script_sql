if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PH_WH_発注2014F_ﾊﾟﾗﾚﾙID_テーブル最適化]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PH_WH_発注2014F_ﾊﾟﾗﾚﾙID_テーブル最適化]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE PH_WH_発注2014F_ﾊﾟﾗﾚﾙID_テーブル最適化
	@parallelIndex	numeric(1, 0)	-- 複数起動されたTHP290がそれぞれ個別に持つパラレルID
AS
BEGIN
/************************************************************************
 *  オブジェクト: [PH_WH_発注2014F_ﾊﾟﾗﾚﾙID_テーブル最適化]
 *  機能概要    : THP290からの利用を想定した、[WH_発注2014F_ﾊﾟﾗﾚﾙID]を最適化するためのプロシージャ。
 *  引数        : パラレルID
 *  戻り値      : 正常終了：0  異常終了：-1
 *  備考        : 以下のテーブルを最適化する。
 *				:　・WH_発注2014F_(パラレルID)
 *  更新履歴    : Rev 19.10.30 No.19_027 発注締処理異常終了時の再処理(s-803) 新規作成 by 松尾
 ************************************************************************/
    
	-- ■指定インデックスのロックなし最適化(再構築)実行
	IF @parallelIndex = 1
		ALTER INDEX [PK_WH_発注2014F_1] ON WH_発注2014F_1 REBUILD WITH (ONLINE = ON)
	IF @parallelIndex = 2
		ALTER INDEX [PK_WH_発注2014F_2] ON WH_発注2014F_2 REBUILD WITH (ONLINE = ON)
	IF @parallelIndex = 3
		ALTER INDEX [PK_WH_発注2014F_3] ON WH_発注2014F_3 REBUILD WITH (ONLINE = ON)
	IF @parallelIndex = 4
		ALTER INDEX [PK_WH_発注2014F_4] ON WH_発注2014F_4 REBUILD WITH (ONLINE = ON)

	-- ◆統計情報の更新
	IF @parallelIndex = 1
		UPDATE STATISTICS WH_発注2014F_1 [PK_WH_発注2014F_1] WITH FULLSCAN
	IF @parallelIndex = 2
		UPDATE STATISTICS WH_発注2014F_2 [PK_WH_発注2014F_2] WITH FULLSCAN
	IF @parallelIndex = 3
		UPDATE STATISTICS WH_発注2014F_3 [PK_WH_発注2014F_3] WITH FULLSCAN
	IF @parallelIndex = 4
		UPDATE STATISTICS WH_発注2014F_4 [PK_WH_発注2014F_4] WITH FULLSCAN
    
    IF @@error = 0
        RETURN 0
    ELSE
        RETURN -1
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
