#!/usr/bin/env python3

import argparse
import pandas as pd

def parse_attributes(attr_string):
    """
    Parses the GTF attribute column (9th column) into a dictionary.
    Example attribute string:
    gene_id "ENSG00000223972"; gene_name "DDX11L1"; ...
    """
    attrs = {}
    for attr in attr_string.strip().split(';'):
        if attr.strip() == '':
            continue
        key_value = attr.strip().split(' ', 1)
        if len(key_value) == 2:
            key, value = key_value
            attrs[key] = value.strip('"')
    return attrs

def main():
    parser = argparse.ArgumentParser(description="Extract gene_id and gene_name from GTF")
    parser.add_argument("-i", "--input", required=True, help="Input GTF file")
    parser.add_argument("-o", "--output", required=True, help="Output TSV file")
    args = parser.parse_args()

    data = []

    with open(args.input, 'r') as gtf:
        for line in gtf:
            if line.startswith('#'):
                continue
            fields = line.strip().split('\t')
            if len(fields) < 9:
                continue
            feature_type = fields[2]
            if feature_type != 'gene':
                continue
            attributes = parse_attributes(fields[8])
            gene_id = attributes.get('gene_id')
            gene_name = attributes.get('gene_name')
            if gene_id and gene_name:
                data.append({'gene_id': gene_id, 'gene_name': gene_name})

    # Use pandas to create a DataFrame and write output
    df = pd.DataFrame(data)
    df.drop_duplicates(inplace=True)  # Remove duplicates if any
    df.to_csv(args.output, sep='\t', index=False)

    print(f"Extracted {len(df)} genes to {args.output}")

if __name__ == "__main__":
    main()

    # argparse lab03 