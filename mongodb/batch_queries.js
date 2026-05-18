const dbName = "nasa_logs";

const conn = new Mongo();

const db = conn.getDB(dbName);

const batchId = BATCH_ID;
const startDate = START_DATE;
const endDate = END_DATE;

print("=========================================");
print(`Processing Batch ${batchId}`);
print(`${startDate} -> ${endDate}`);
print("=========================================");

const filter = {
    log_date: {
        $gte: startDate,
        $lte: endDate
    }
};


print("\n=== QUERY 1: Daily Traffic Summary ===");

db.parsed_logs.aggregate([

    {
        $match: filter
    },

    {
        $group: {
            _id: {
                log_date: "$log_date",
                status_code: "$status_code"
            },

            request_count: {
                $sum: 1
            },

            total_bytes: {
                $sum: "$bytes_transferred"
            }
        }
    },

    {
        $sort: {
            "_id.log_date": 1,
            "_id.status_code": 1
        }
    }

]).forEach(printjson);



print("\n=== QUERY 2: Top Requested Resources ===");

db.parsed_logs.aggregate([

    {
        $match: filter
    },

    {
        $group: {

            _id: "$resource_path",

            request_count: {
                $sum: 1
            },

            total_bytes: {
                $sum: "$bytes_transferred"
            },

            hosts: {
                $addToSet: "$host"
            }
        }
    },

    {
        $project: {

            request_count: 1,

            total_bytes: 1,

            distinct_host_count: {
                $size: "$hosts"
            }
        }
    },

    {
        $sort: {
            request_count: -1
        }
    },

    {
        $limit: 20
    }

]).forEach(printjson);



print("\n=== QUERY 3: Hourly Error Analysis ===");

db.parsed_logs.aggregate([

    {
        $match: filter
    },

    {
        $group: {

            _id: {
                log_date: "$log_date",
                log_hour: "$log_hour"
            },

            total_requests: {
                $sum: 1
            },

            error_requests: {

                $sum: {

                    $cond: [

                        {
                            $and: [
                                { $gte: ["$status_code", 400] },
                                { $lte: ["$status_code", 599] }
                            ]
                        },

                        1,
                        0
                    ]
                }
            },

            error_hosts: {

                $addToSet: {

                    $cond: [

                        {
                            $and: [
                                { $gte: ["$status_code", 400] },
                                { $lte: ["$status_code", 599] }
                            ]
                        },

                        "$host",
                        null
                    ]
                }
            }
        }
    },

    {
        $project: {

            total_requests: 1,

            error_requests: 1,

            error_rate: {

                $cond: [

                    {
                        $eq: ["$total_requests", 0]
                    },

                    0,

                    {
                        $divide: [
                            "$error_requests",
                            "$total_requests"
                        ]
                    }
                ]
            },

            distinct_error_hosts: {
                $size: "$error_hosts"
            }
        }
    },

    {
        $sort: {
            "_id.log_date": 1,
            "_id.log_hour": 1
        }
    }

]).forEach(printjson);