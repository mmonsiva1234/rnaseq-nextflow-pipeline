#!/usr/bin/env python3

import pandas as pd
import argparse
from pathlib import Path


def merge_verse_counts(files, output_file):
    merged_df = None

    for f in files:
        f = Path(f)
        sample_name = f.stem.replace('.exon', '')
        # Read the VERSE file and skip the header row
        df = pd.read_csv(f, sep='\t', header=0, usecols=[0, 1])
        df.columns = ['gene', sample_name]

        if merged_df is None:
            merged_df = df
        else:
            merged_df = pd.merge(merged_df, df, on='gene', how='outer')

    merged_df.fillna(0, inplace=True)
    merged_df.iloc[:, 1:] = merged_df.iloc[:, 1:].astype(int)
    merged_df.to_csv(output_file, sep='\t', index=False)
    print(f"Merged counts matrix written to {output_file}")
    print(Path(output_file).resolve())


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Merge multiple VERSE exon count files")
    parser.add_argument("-i", "--input", nargs="+", required=True, help="List of exon count files")
    parser.add_argument("-o", "--output", required=True, help="Output file name (e.g., merged_counts.csv)")
    args = parser.parse_args()

    merge_verse_counts(args.input, args.output)

